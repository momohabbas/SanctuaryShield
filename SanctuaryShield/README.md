# SanctuaryShield Smart Contract

A mystical sanctuary protection system for sacred artifacts on the Stacks blockchain. This smart contract provides a comprehensive framework for summoning sentinels, consecrating artifacts, and maintaining divine protection through blockchain technology.

## Overview

SanctuaryShield is a Clarity smart contract that implements a mystical protection system where users can:

- **Summon Sacred Sentinels**: Create guardian entities to protect artifacts
- **Consecrate Artifacts**: Place valuable items under divine protection
- **Manage Blessings**: Grant and revoke special powers to sentinels
- **Record Sacred History**: Maintain an immutable record of all rituals
- **Control Sanctuary State**: Manage emergency modes and access controls

## Core Concepts

### Sacred Sentinels
Guardian entities that protect artifacts. Each sentinel has:
- **Shrine Keeper**: The principal who summoned the sentinel
- **Sentinel Spirit**: The guardian entity's address
- **Divine Tier**: Power level (1-5)
- **Awakening State**: Active/dormant status
- **Last Vigil**: Timestamp of last activity

### Protected Artifacts
Items under divine protection with:
- **Artifact Essence**: Descriptive identifier (max 50 chars)
- **Divine Power**: Protection strength level
- **Ward Status**: Additional protection layer
- **Consecration Time**: When protection was granted

### Sacred Witnesses
Registered observers who can validate sanctuary activities:
- **Witness Spirit**: The witness's principal address
- **Witness Domain**: Their area of expertise/authority

### Sanctuary Annals
Immutable historical records of all sanctuary activities including rituals, state changes, and divine interventions.

## Contract Architecture

### Data Structures

```clarity
;; Core mappings
sacred-sentinels: { sentinel-id } -> sentinel-data
protected-artifacts: { artifact-id } -> artifact-data  
sentinel-blessings: { sentinel-id, blessing-type } -> blessing-data
sacred-witnesses: { shrine-keeper, witness-id } -> witness-data
sanctuary-annals: { annal-id } -> ritual-record
```

### State Variables

- `sentinel-count`: Total summoned sentinels
- `artifact-count`: Total consecrated artifacts  
- `sanctuary-sealed`: Emergency lockdown state
- `apocalypse-mode`: Extreme emergency state
- `ritual-cooldown`: Time between major rituals (~24 hours default)
- `sacred-treasury`: Collected offerings

### Access Control

- **Sanctuary Oracle**: Contract deployer with administrative privileges
- **Shrine Keepers**: Users who summon and manage sentinels
- **Sentinel Spirits**: Guardian entities that can perform vigils

## Installation & Deployment

### Prerequisites

- Stacks CLI installed
- Clarinet development environment
- STX tokens for deployment

### Deployment Steps

1. **Clone and Setup**
```bash
git clone <repository-url>
cd sanctuary-shield
clarinet check
```

2. **Test Locally**
```bash
clarinet test
```

3. **Deploy to Testnet**
```bash
clarinet deploy --testnet
```

4. **Deploy to Mainnet**
```bash
clarinet deploy --mainnet
```

## Usage Guide

### 1. Summoning a Sacred Sentinel

```clarity
(contract-call? .sanctuary-shield summon-sentinel 
    'SP1234...ABCD  ;; sentinel-spirit address
    u3              ;; divine-tier (1-5)
)
```

### 2. Consecrating an Artifact

```clarity
(contract-call? .sanctuary-shield consecrate-artifact 
    u1                    ;; sentinel-id
    "Ancient Relic"       ;; artifact-essence
    u100                  ;; divine-power
)
```

### 3. Managing Blessing Powers

```clarity
;; Grant blessing
(contract-call? .sanctuary-shield bestow-blessing 
    u1           ;; sentinel-id
    "protection" ;; blessing-type
)

;; Remove blessing
(contract-call? .sanctuary-shield withdraw-blessing 
    u1           ;; sentinel-id
    "protection" ;; blessing-type
)
```

### 4. Monitoring Sentinel Status

```clarity
;; Sentinel performs vigil to maintain awakened state
(contract-call? .sanctuary-shield sentinel-vigil u1)

;; Toggle awakened/dormant state
(contract-call? .sanctuary-shield toggle-sentinel-awakening u1)
```

### 5. Artifact Protection Management

```clarity
;; Enable/disable ward protection
(contract-call? .sanctuary-shield toggle-artifact-ward u1)
```

## API Reference

### Read-Only Functions

#### `get-sacred-sentinel (sentinel-id uint)`
Returns complete sentinel information.

**Returns:** `(optional sentinel-data)`

#### `get-protected-artifact (artifact-id uint)`  
Returns artifact details and protection status.

**Returns:** `(optional artifact-data)`

#### `has-blessing (sentinel-id uint) (blessing-type string-ascii)`
Checks if sentinel has specific blessing.

**Returns:** `bool`

#### `get-sanctuary-status ()`
Returns overall sanctuary state.

**Returns:** 
```clarity
{
  sealed: bool,
  apocalypse-mode: bool,
  total-sentinels: uint,
  total-artifacts: uint,
  sacred-treasury: uint
}
```

#### `get-sanctuary-annal (annal-id uint)`
Retrieves historical ritual record.

**Returns:** `(optional ritual-record)`

#### `is-sanctuary-oracle (address principal)`
Verifies if address has oracle privileges.

**Returns:** `bool`

### Public Functions

#### Core Operations
- `summon-sentinel`: Create new guardian
- `consecrate-artifact`: Place item under protection
- `toggle-sentinel-awakening`: Change sentinel state
- `sentinel-vigil`: Maintain sentinel activity
- `bestow-blessing`/`withdraw-blessing`: Manage powers
- `toggle-artifact-ward`: Control protection layers

#### Administrative (Oracle Only)
- `invoke-apocalypse-mode`/`restore-from-apocalypse`: Emergency controls
- `toggle-sanctuary-seal`: Lock/unlock sanctuary
- `update-ritual-cooldown`: Modify timing constraints

#### Community
- `register-sacred-witness`: Add trusted observers

## Security Features

### Access Control
- **Oracle Privileges**: Critical functions restricted to contract deployer
- **Ownership Validation**: Users can only modify their own sentinels/artifacts
- **State Checks**: Operations blocked during emergency modes

### Emergency Systems
- **Sanctuary Seal**: Prevents all non-administrative operations
- **Apocalypse Mode**: Extreme emergency state for crisis situations
- **Ritual Cooldowns**: Prevents rapid-fire operations

### Data Integrity
- **Immutable Annals**: All activities permanently recorded
- **Validation Checks**: Input validation and state verification
- **Error Handling**: Comprehensive error codes and messages

## Examples

### Complete Workflow Example

```clarity
;; 1. Summon a Tier 3 sentinel
(contract-call? .sanctuary-shield summon-sentinel 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
    u3)

;; 2. Consecrate a powerful artifact  
(contract-call? .sanctuary-shield consecrate-artifact 
    u1 
    "Crystal of Eternal Light" 
    u500)

;; 3. Grant protection blessing
(contract-call? .sanctuary-shield bestow-blessing 
    u1 
    "divine-shield")

;; 4. Enable ward protection
(contract-call? .sanctuary-shield toggle-artifact-ward u1)

;; 5. Register as witness
(contract-call? .sanctuary-shield register-sacred-witness 
    u1 
    'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE 
    "artifact-guardian")
```

### Emergency Response Example

```clarity
;; Oracle emergency response
(contract-call? .sanctuary-shield toggle-sanctuary-seal)  ;; Lock sanctuary
(contract-call? .sanctuary-shield invoke-apocalypse-mode) ;; Crisis mode

;; Later restoration
(contract-call? .sanctuary-shield restore-from-apocalypse)
(contract-call? .sanctuary-shield toggle-sanctuary-seal)  ;; Unlock sanctuary
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 300 | `err-oracle-only` | Function restricted to oracle |
| 301 | `err-artifact-missing` | Referenced item doesn't exist |
| 302 | `err-blessing-denied` | Insufficient permissions |
| 303 | `err-essence-depleted` | Insufficient power/resources |
| 304 | `err-invalid-offering` | Invalid input parameters |
| 305 | `err-ward-exists` | Ward already active |
| 306 | `err-sentinel-dormant` | Sentinel not awakened |
| 307 | `err-ritual-cooling` | Cooldown period active |
| 308 | `err-invalid-sentinel` | Sentinel validation failed |

## Best Practices

### For Shrine Keepers
1. **Regular Vigils**: Ensure sentinel spirits perform regular vigils
2. **Appropriate Tiers**: Choose sentinel divine-tier based on artifact value
3. **Blessing Management**: Grant only necessary blessings to minimize attack surface
4. **Ward Activation**: Enable wards for high-value artifacts

### For Developers
1. **Error Handling**: Always check return values and handle errors
2. **State Validation**: Verify sanctuary status before operations
3. **Gas Optimization**: Batch operations when possible
4. **Access Control**: Verify permissions before sensitive operations

### Security Considerations
1. **Oracle Trust**: The sanctuary oracle has significant power
2. **Emergency Modes**: Understand implications of sealed/apocalypse states
3. **Blessing Scope**: Carefully consider blessing types and their implications
4. **Witness Verification**: Validate witness credentials and domains

## Contributing

We welcome contributions to SanctuaryShield! Please:

1. Fork the repository
2. Create feature branches
3. Add comprehensive tests
4. Follow Clarity best practices
5. Submit pull requests with detailed descriptions

### Development Setup

```bash
npm install -g @stacks/cli clarinet
git clone <repository>
cd sanctuary-shield
clarinet check
clarinet test