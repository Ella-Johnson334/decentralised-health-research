# Decentralised Health Research Platform

A blockchain-based platform for patient-controlled health research that gives individuals ownership of their health data and direct input into research priorities.

## Overview

This platform empowers patients by providing them with complete control over their health data while enabling them to participate meaningfully in medical research. By leveraging blockchain technology, we ensure data sovereignty, transparent consent management, and democratic input into research priorities.

## Core Features

### Data Sovereignty
- Patient-controlled health data sharing with granular consent mechanisms
- Privacy protection through cryptographic controls
- Research participation tracking and compensation for data contribution
- Transparent reporting on data usage and research outcomes
- Coordination with medical researchers under patient-defined terms and ethical guidelines

### Research Democracy
- Patient input into research priorities and funding allocation
- Community-driven research projects addressing patient-identified health needs
- Peer review and validation of research outcomes by patient communities
- Education and advocacy training for meaningful participation in health research governance

## Smart Contracts

### 1. Data Sovereignty Contract
Manages all aspects of patient data control including:
- Granular consent management for data sharing
- Research participation enrollment and tracking
- Compensation distribution for data contributors
- Audit trails for data usage and research outcomes
- Researcher access management under patient-defined terms

### 2. Research Democracy Contract
Facilitates patient participation in research governance:
- Research priority voting and proposal submission
- Community-driven project funding and management
- Peer review processes for research validation
- Patient education and advocacy resource distribution
- Research outcome tracking and community feedback

## Technical Stack

- **Blockchain**: Stacks blockchain using Clarity smart contracts
- **Language**: Clarity
- **Development Tool**: Clarinet

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd decentralised-health-research

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
clarinet test
```

## Contract Architecture

The platform uses two main contracts that work independently:

1. **data-sovereignty.clar** - Handles patient data control and research participation
2. **research-democracy.clar** - Manages community governance and research prioritization

## Use Cases

- **Patients**: Control health data, participate in research, earn compensation, influence research priorities
- **Researchers**: Access consented patient data, collaborate under ethical guidelines, receive community validation
- **Healthcare Providers**: Contribute to patient-controlled data repositories, support research initiatives
- **Research Institutions**: Align research priorities with patient needs, ensure ethical data usage

## Security & Privacy

- All patient data references stored on-chain are encrypted or hashed
- Granular consent mechanisms ensure patients control exactly what data is shared
- Transparent audit trails for all data access and usage
- Immutable records of research outcomes and data contributions

## Roadmap

- [ ] Phase 1: Core data sovereignty and consent management
- [ ] Phase 2: Research democracy and voting mechanisms
- [ ] Phase 3: Integration with healthcare data standards (FHIR, HL7)
- [ ] Phase 4: Cross-platform interoperability
- [ ] Phase 5: Advanced analytics and outcome tracking

## Contributing

We welcome contributions from the community. Please read our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License.

## Contact

For questions and support, please open an issue in the repository.

---

**Empowering patients, advancing research, democratizing healthcare.**
