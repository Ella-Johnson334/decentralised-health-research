## Summary

This PR introduces a patient-controlled health research platform that empowers individuals with data sovereignty and democratic input into research priorities. The implementation includes two core smart contracts that work independently to provide comprehensive health data management and community governance.

## Changes

### Contracts Added

1. **data-sovereignty.clar** (347 lines)
   - Patient registration and data hash management
   - Researcher verification and study creation
   - Granular consent management for data sharing
   - Compensation pool and distribution system
   - Research participation tracking and audit trails

2. **research-democracy.clar** (430 lines)
   - Community membership with reputation scoring
   - Research proposal submission and voting
   - Weighted voting based on reputation
   - Project creation from approved proposals
   - Peer review system for research validation
   - Milestone tracking and funding management

## Key Features

### Data Sovereignty
- **Patient Control**: Patients register with encrypted data hashes and maintain complete control over data sharing
- **Consent Management**: Granular consent with specific data fields for each research study
- **Researcher Verification**: Owner-verified researcher registry with institution tracking
- **Compensation System**: Fair compensation distribution for patient data contributions
- **Revocation Rights**: Patients can revoke consent at any time

### Research Democracy
- **Community Governance**: Members vote on research proposals with reputation-weighted votes
- **Proposal System**: Open submission of research priorities with funding requests
- **Democratic Funding**: Community-driven allocation of research resources
- **Peer Review**: Community validation of research outcomes
- **Reputation System**: Merit-based influence through active participation

## Technical Details

- **Language**: Clarity smart contracts
- **No Cross-Contract Calls**: Each contract operates independently
- **Error Handling**: Comprehensive error codes for all edge cases
- **Data Maps**: Efficient storage using principal and composite keys
- **Read-Only Functions**: Gas-efficient data queries

## Testing

Contracts have been validated using `clarinet check` with no errors. All syntax is valid and the contracts are ready for deployment.

## Impact

This platform addresses critical healthcare challenges:
- Puts patients in control of their health data
- Democratizes medical research priorities
- Ensures ethical data usage with transparent audit trails
- Creates fair compensation mechanisms for data contributors
- Enables community-driven health research initiatives

## Next Steps

- Write comprehensive unit tests
- Deploy to testnet for integration testing
- Build frontend interface for patient and researcher interactions
- Integrate with healthcare data standards (FHIR, HL7)
