# PhotographyChain

A decentralized photography portfolio and skill reward system that gamifies photographic artistry and technical mastery on Stacks blockchain.

## Features

- Photo session management with genre type and technical difficulty tracking
- Composition-based reward system with artistic level bonuses
- Equipment preservation mechanics with time-based bonuses
- Photo exhibition creation for advanced photographers
- Photography workshop hosting system for education
- Competition participation with entry fees and rewards

## Smart Contract Functions

### Public Functions
- `start-photo-session` - Begin photo session with genre and technical difficulty
- `complete-photo-shoot` - Complete shoot and earn rewards based on composition
- `claim-photo-rewards` - Claim accumulated photo tokens
- `preserve-equipment` - Preserve equipment for enhanced rewards
- `release-preserved-equipment` - Release equipment with time-based bonuses
- `create-photo-exhibition` - Create exhibitions for bonus rewards
- `conduct-photo-workshop` - Host workshops for teaching bonuses
- `enter-photo-competition` - Enter competitions for competitive rewards

### Read-Only Functions
- `get-photo-activity-count` - Get total photo activities for user
- `get-photo-token-balance` - Get current token balance
- `get-artistic-level` - Get current artistic mastery level
- `get-portfolio-count` - Get number of portfolio pieces created
- `get-preserved-equipment` - Get current preserved equipment amount
- `get-technical-mastery` - Get technical skill mastery level
- `get-studio-stats` - Get platform-wide photography statistics
- `calculate-photo-reward` - Calculate potential photo rewards

## Photography Mechanics
- Technical difficulty affects shooting time requirements
- Composition scores (0-100) provide bonus rewards
- Equipment preservation adds time-based reward multipliers
- Exhibitions unlock at higher artistic levels
- Early equipment release incurs penalties

## Usage

Deploy the contract to create a gamified photography ecosystem where photographers can earn rewards for artistic excellence, technical mastery, and community engagement.

## License

MIT