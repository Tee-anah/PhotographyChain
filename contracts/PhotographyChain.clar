;; PhotographyChain: Photography Portfolio and Skill Reward System
;; Version: 1.0.0

;; Constants
(define-constant STUDIO_CAPACITY u2600000)
(define-constant BASE_PHOTO_REWARD u32)
(define-constant ARTISTIC_BONUS u14)
(define-constant MAX_PHOTOGRAPHER_LEVEL u18)
(define-constant ERR_INVALID_PHOTO_ACTIVITY u1)
(define-constant ERR_NO_PHOTO_TOKENS u2)
(define-constant ERR_STUDIO_CAPACITY_EXCEEDED u3)
(define-constant BLOCKS_PER_PHOTO_SEASON u2304)
(define-constant EQUIPMENT_PRESERVATION_MULTIPLIER u7)
(define-constant MIN_PRESERVATION_PERIOD u1152)
(define-constant EARLY_PHOTO_PENALTY u20)

;; Data Variables
(define-data-var total-photo-tokens-distributed uint u0)
(define-data-var total-photo-activities uint u0)
(define-data-var studio-supervisor principal tx-sender)

;; Data Maps
(define-map photographer-activities principal uint)
(define-map photographer-photo-tokens principal uint)
(define-map photo-session-start-time principal uint)
(define-map photographer-artistic-level principal uint)
(define-map photographer-last-activity principal uint)
(define-map photographer-preserved-equipment principal uint)
(define-map photographer-preservation-start-block principal uint)
(define-map photo-genre-specialty principal uint)
(define-map photographer-portfolio-count principal uint)
(define-map technical-skill-mastery principal uint)

;; Public Functions
(define-public (start-photo-session (genre-type uint) (technical-difficulty uint))
  (let
    (
      (photographer tx-sender)
    )
    (asserts! (and (> genre-type u0) (> technical-difficulty u0) (<= technical-difficulty u10)) (err ERR_INVALID_PHOTO_ACTIVITY))
    (map-set photo-session-start-time photographer burn-block-height)
    (map-set photo-genre-specialty photographer genre-type)
    (ok true)
  ))

(define-public (complete-photo-shoot (technical-difficulty uint) (composition-score uint))
  (let
    (
      (photographer tx-sender)
      (start-block (default-to u0 (map-get? photo-session-start-time photographer)))
      (blocks-shooting (- burn-block-height start-block))
      (last-activity-block (default-to u0 (map-get? photographer-last-activity photographer)))
      (artistic-level (default-to u0 (map-get? photographer-artistic-level photographer)))
      (capped-artistic (if (<= artistic-level MAX_PHOTOGRAPHER_LEVEL) artistic-level MAX_PHOTOGRAPHER_LEVEL))
      (technical-bonus (default-to u0 (map-get? technical-skill-mastery photographer)))
      (composition-bonus (/ (* composition-score u10) u100))
      (photo-reward (+ BASE_PHOTO_REWARD (* capped-artistic ARTISTIC_BONUS) technical-bonus composition-bonus))
    )
    (asserts! (and (> start-block u0) (>= blocks-shooting technical-difficulty) (<= composition-score u100)) (err ERR_INVALID_PHOTO_ACTIVITY))
    
    (map-set photographer-activities photographer (+ (default-to u0 (map-get? photographer-activities photographer)) u1))
    (map-set photographer-photo-tokens photographer (+ (default-to u0 (map-get? photographer-photo-tokens photographer)) photo-reward))
    
    (if (< (- burn-block-height last-activity-block) BLOCKS_PER_PHOTO_SEASON)
      (map-set photographer-artistic-level photographer (+ artistic-level u1))
      (map-set photographer-artistic-level photographer u1)
    )
    
    (if (>= composition-score u88)
      (begin
        (map-set photographer-portfolio-count photographer (+ (default-to u0 (map-get? photographer-portfolio-count photographer)) u1))
        (map-set technical-skill-mastery photographer (+ technical-bonus u6))
      )
      true
    )
    
    (map-set photographer-last-activity photographer burn-block-height)
    (var-set total-photo-activities (+ (var-get total-photo-activities) u1))
    (var-set total-photo-tokens-distributed (+ (var-get total-photo-tokens-distributed) photo-reward))
    
    (asserts! (<= (var-get total-photo-tokens-distributed) STUDIO_CAPACITY) (err ERR_STUDIO_CAPACITY_EXCEEDED))
    (ok photo-reward)
  ))

(define-public (claim-photo-rewards)
  (let
    (
      (photographer tx-sender)
      (token-balance (default-to u0 (map-get? photographer-photo-tokens photographer)))
    )
    (asserts! (> token-balance u0) (err ERR_NO_PHOTO_TOKENS))
    (map-set photographer-photo-tokens photographer u0)
    (ok token-balance)
  ))

;; Equipment Preservation Features
(define-public (preserve-equipment (amount uint))
  (let
    (
      (photographer tx-sender)
    )
    (asserts! (> amount u0) (err ERR_INVALID_PHOTO_ACTIVITY))
    (asserts! (>= (var-get total-photo-tokens-distributed) amount) (err ERR_STUDIO_CAPACITY_EXCEEDED))
    
    (map-set photographer-preserved-equipment photographer amount)
    (map-set photographer-preservation-start-block photographer burn-block-height)
    (var-set total-photo-tokens-distributed (- (var-get total-photo-tokens-distributed) amount))
    (ok amount)
  ))

(define-public (release-preserved-equipment)
  (let
    (
      (photographer tx-sender)
      (preserved-amount (default-to u0 (map-get? photographer-preserved-equipment photographer)))
      (preservation-start-block (default-to u0 (map-get? photographer-preservation-start-block photographer)))
      (blocks-preserved (- burn-block-height preservation-start-block))
      (penalty (if (< blocks-preserved MIN_PRESERVATION_PERIOD) (/ (* preserved-amount EARLY_PHOTO_PENALTY) u100) u0))
      (preservation-bonus (if (>= blocks-preserved MIN_PRESERVATION_PERIOD) (/ (* preserved-amount EQUIPMENT_PRESERVATION_MULTIPLIER) u100) u0))
      (final-amount (+ (- preserved-amount penalty) preservation-bonus))
    )
    (asserts! (> preserved-amount u0) (err ERR_NO_PHOTO_TOKENS))
    
    (map-set photographer-preserved-equipment photographer u0)
    (map-set photographer-preservation-start-block photographer u0)
    (var-set total-photo-tokens-distributed (+ (var-get total-photo-tokens-distributed) final-amount))
    (ok final-amount)
  ))

(define-public (create-photo-exhibition (exhibition-name (string-utf8 64)) (photo-count uint))
  (let
    (
      (photographer tx-sender)
      (artistic-level (default-to u0 (map-get? photographer-artistic-level photographer)))
      (portfolio-count (default-to u0 (map-get? photographer-portfolio-count photographer)))
      (exhibition-bonus (+ (* photo-count u25) (* portfolio-count u12) BASE_PHOTO_REWARD))
    )
    (asserts! (and (> (len exhibition-name) u0) (>= artistic-level u10) (> photo-count u0)) (err ERR_INVALID_PHOTO_ACTIVITY))
    
    (map-set photographer-photo-tokens photographer (+ (default-to u0 (map-get? photographer-photo-tokens photographer)) exhibition-bonus))
    (var-set total-photo-tokens-distributed (+ (var-get total-photo-tokens-distributed) exhibition-bonus))
    
    (ok exhibition-bonus)
  ))

(define-public (conduct-photo-workshop (participant-count uint) (workshop-duration uint))
  (let
    (
      (photographer tx-sender)
      (artistic-level (default-to u0 (map-get? photographer-artistic-level photographer)))
      (technical-mastery (default-to u0 (map-get? technical-skill-mastery photographer)))
      (workshop-bonus (+ (* participant-count u30) (* workshop-duration u8) (* technical-mastery u3)))
    )
    (asserts! (and (> participant-count u0) (> workshop-duration u0) (>= artistic-level u12)) (err ERR_INVALID_PHOTO_ACTIVITY))
    
    (map-set photographer-photo-tokens photographer (+ (default-to u0 (map-get? photographer-photo-tokens photographer)) workshop-bonus))
    (var-set total-photo-tokens-distributed (+ (var-get total-photo-tokens-distributed) workshop-bonus))
    
    (ok workshop-bonus)
  ))

(define-public (enter-photo-competition (competition-level uint) (entry-fee uint))
  (let
    (
      (photographer tx-sender)
      (artistic-level (default-to u0 (map-get? photographer-artistic-level photographer)))
      (portfolio-count (default-to u0 (map-get? photographer-portfolio-count photographer)))
      (competition-bonus (+ (* competition-level u40) (* portfolio-count u8)))
    )
    (asserts! (and (> competition-level u0) (>= artistic-level u6) (> entry-fee u0)) (err ERR_INVALID_PHOTO_ACTIVITY))
    (asserts! (>= (var-get total-photo-tokens-distributed) entry-fee) (err ERR_STUDIO_CAPACITY_EXCEEDED))
    
    (map-set photographer-photo-tokens photographer (+ (default-to u0 (map-get? photographer-photo-tokens photographer)) competition-bonus))
    (var-set total-photo-tokens-distributed (+ (- (var-get total-photo-tokens-distributed) entry-fee) competition-bonus))
    
    (ok competition-bonus)
  ))

;; Read-Only Functions
(define-read-only (get-photo-activity-count (user principal))
  (default-to u0 (map-get? photographer-activities user)))

(define-read-only (get-photo-token-balance (user principal))
  (default-to u0 (map-get? photographer-photo-tokens user)))

(define-read-only (get-artistic-level (user principal))
  (default-to u0 (map-get? photographer-artistic-level user)))

(define-read-only (get-portfolio-count (user principal))
  (default-to u0 (map-get? photographer-portfolio-count user)))

(define-read-only (get-preserved-equipment (user principal))
  (default-to u0 (map-get? photographer-preserved-equipment user)))

(define-read-only (get-technical-mastery (user principal))
  (default-to u0 (map-get? technical-skill-mastery user)))

(define-read-only (get-studio-stats)
  {
    total-photo-activities: (var-get total-photo-activities),
    total-photo-tokens-distributed: (var-get total-photo-tokens-distributed),
    studio-capacity: STUDIO_CAPACITY
  })

(define-read-only (calculate-photo-reward (artistic-level uint) (composition-score uint) (technical-bonus uint))
  (let
    (
      (capped-artistic (if (<= artistic-level MAX_PHOTOGRAPHER_LEVEL) artistic-level MAX_PHOTOGRAPHER_LEVEL))
      (composition-bonus (/ (* composition-score u10) u100))
    )
    (+ BASE_PHOTO_REWARD (* capped-artistic ARTISTIC_BONUS) technical-bonus composition-bonus)
  ))

;; Private Functions
(define-private (is-studio-supervisor)
  (is-eq tx-sender (var-get studio-supervisor)))

(define-private (validate-photo-parameters (technical-difficulty uint) (composition-score uint))
  (and (> technical-difficulty u0) (<= composition-score u100)))