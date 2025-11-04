## Overview

This pull request introduces the core smart contract infrastructure for **Oncall-Adrenaline-Stabilizer**, a blockchain-based system designed to manage on-call runbooks and transform alert titles into poetic expressions. The implementation leverages Clarity smart contracts on the Stacks blockchain to provide decentralized, immutable management of operational documentation and alerting systems.

## Changes

### Contracts Added

#### 1. `runbook-schrodinger.clar` (325 lines)
A quantum-inspired runbook management system that handles documentation lifecycle with a philosophical twist—runbooks exist in a superposition state until observed.

**Key Features:**
- **Runbook Registration**: Create and register new runbooks with version tracking
- **Archival System**: Archive runbooks to Confluence spaces with location tracking
- **Access Control**: Granular permissions (view, edit, archive) per user per runbook
- **Observation Tracking**: Track how many times runbooks have been accessed
- **Version Management**: Update runbook versions with full audit trail
- **Maintenance Mode**: Global toggle for system maintenance
- **User Statistics**: Track per-user runbook creation and archival metrics

**Data Structures:**
- 5 data maps for runbooks, titles, metadata, access control, and user statistics
- 3 data variables for counters and system state
- 9 error constants for comprehensive error handling
- 4 status constants (active, archived, deprecated, quantum)

**Public Functions:**
- `register-runbook`: Create new runbook entries
- `archive-runbook`: Archive runbooks to specified locations
- `update-runbook-version`: Version control for runbooks
- `observe-runbook`: Track runbook access patterns
- `grant-access`: Manage user permissions
- `update-confluence-url`: Link to external documentation
- `toggle-maintenance-mode`: System-wide maintenance control

**Read-Only Functions:**
- `get-runbook`: Retrieve runbook by ID
- `get-runbook-by-title`: Search by title
- `get-runbook-metadata`: Access metadata
- `get-user-access`: Check permissions
- `get-runbook-count`: Total runbook count
- `get-archived-count`: Archived runbook count
- `get-user-stats`: User-specific statistics
- `is-runbook-archived`: Check archival status
- `get-maintenance-status`: System maintenance state

#### 2. `alert-title-poet.clar` (370 lines)
A creative alert transformation system that converts mundane alert messages into poetic expressions with configurable styles and rhyme schemes.

**Key Features:**
- **Alert Submission**: Submit alerts with priority levels
- **Poetic Transformation**: Convert alerts using multiple poetic styles (couplet, haiku, limerick, cryptic)
- **Retransformation**: Change poetic style of existing alerts
- **Style Preferences**: User-specific style and rhyme preferences
- **Rating System**: Rate transformed alerts (1-5 scale)
- **Tagging**: Add up to 5 tags per alert
- **Category Management**: Organize alerts by categories
- **Syllable Counting**: Automatic syllable calculation for poetic meter
- **Rhyme Schemes**: Optional rhyme pattern enforcement
- **User Quotas**: Configurable max alerts per user

**Data Structures:**
- 6 data maps for alerts, originals, metadata, user stats, ratings, and preferences
- 5 data variables for counters and global settings
- 8 error constants for validation
- 4 priority levels (low, medium, high, critical)
- 4 poetic styles (couplet, haiku, limerick, cryptic)

**Public Functions:**
- `submit-alert`: Create poetically transformed alerts
- `retransform-alert`: Change transformation style
- `set-style-preference`: Configure personal preferences
- `rate-alert`: Provide feedback on transformations
- `add-alert-tags`: Tag alerts for organization
- `update-category`: Categorize alerts
- `toggle-global-rhyme`: Enable/disable rhyming globally
- `set-default-style`: Set system-wide default style
- `update-max-alerts`: Configure per-user limits

**Read-Only Functions:**
- `get-alert`: Retrieve alert by ID
- `get-alert-by-original`: Search by original title
- `get-alert-metadata`: Access metadata and syllable counts
- `get-user-stats`: User submission statistics
- `get-user-preferences`: User style preferences
- `get-alert-rating`: Check ratings
- `get-alert-count`: Total alert count
- `get-total-transformed`: Transformation count
- `get-default-style`: Current default style
- `is-rhyme-enabled`: Rhyme preference status
- `get-max-alerts-per-user`: Current user quota

### Technical Implementation

**Architecture Decisions:**
- Pure Clarity implementation without cross-contract calls
- No trait usage for maximum simplicity
- Comprehensive error handling with descriptive codes
- Event logging via print statements for all major operations
- Principal-based authorization for security
- Map-based storage for efficient lookups
- Default values for graceful degradation

**Security Measures:**
- Input validation on all public functions
- Principal verification for ownership checks
- Access control via permission maps
- Bounds checking on ratings and quotas
- Status validation before state changes
- Owner-only administrative functions

**Code Quality:**
- Clean separation of public, private, and read-only functions
- Consistent naming conventions
- Comprehensive documentation in code comments
- Type-safe operations throughout
- Idiomatic Clarity patterns

### Testing

Both contracts pass `clarinet check` with valid syntax. The implementation includes:
- Proper data structure definitions
- Valid function signatures
- Correct error handling patterns
- Safe unwrap operations
- Type-consistent operations

### Project Structure Updates

```
contracts/
├── runbook-schrodinger.clar    (325 lines)
└── alert-title-poet.clar       (370 lines)

tests/
├── runbook-schrodinger.test.ts (scaffolded)
└── alert-title-poet.test.ts    (scaffolded)

Clarinet.toml                   (updated with both contracts)
```

## Impact

This implementation provides:

1. **Decentralized Documentation Management**: Blockchain-backed runbook storage with immutable audit trails
2. **Creative Alert System**: Transform operational alerts into engaging, memorable messages
3. **Access Control**: Fine-grained permissions for collaborative documentation
4. **Extensibility**: Clean architecture allows future enhancements
5. **User Experience**: Preference-based customization for alert styling
6. **Operational Insights**: Statistics and metrics for documentation usage

## Next Steps

Future enhancements could include:
- Comprehensive TypeScript test suites
- Additional poetic styles (sonnet, free verse, etc.)
- Cross-contract notifications
- Advanced search and filtering
- Batch operations for runbook management
- Analytics dashboard integration
- Multi-signature approval workflows
- Integration with external monitoring systems

## Notes

- Contracts use `stacks-block-height` for timestamping
- All string inputs are ASCII-encoded with length limits
- Maps use composite keys for multi-dimensional lookups
- Optional types handle nullable data gracefully
- No external dependencies keep attack surface minimal
