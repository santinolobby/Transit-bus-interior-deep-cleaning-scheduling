# Transit Bus Interior Deep Cleaning Scheduling

A blockchain-based fleet maintenance platform for coordinating intensive bus cleaning operations, disinfecting surfaces, tracking completion, and maintaining passenger environment standards using Clarity smart contracts.

## Overview

This system provides a decentralized solution for managing transit bus deep cleaning schedules, enabling transit agencies, cleaning crews, and inspectors to coordinate intensive sanitation operations. The platform automates scheduling, crew assignment, completion tracking, inspection verification, and sanitation compliance monitoring.

## Core Features

### Schedule Management
- Create and manage deep cleaning schedules for individual buses
- Assign cleaning crews with specific shift times
- Track schedule status from assignment through completion
- Support for recurring cleaning cycles and emergency cleanings

### Crew Coordination
- Assign cleaning crews to specific buses and time slots
- Track crew check-in and work start times
- Monitor cleaning progress and completion
- Record crew performance metrics

### Completion Tracking
- Document cleaning completion with timestamps
- Track specific cleaning tasks performed (seats, floors, windows, handrails, etc.)
- Record materials used and time spent
- Digital signatures for crew verification

### Inspection System
- Post-cleaning inspection assignments
- Pass/fail verification with detailed notes
- Track inspector identity and inspection time
- Support for re-inspection after failed checks

### Sanitation Standards
- Maintain cleaning protocol requirements
- Track compliance with health department standards
- Document disinfectant types and concentrations used
- Record temperature and humidity conditions during cleaning

## Technical Architecture

### Smart Contract: bus-cleaning-scheduler

The core contract implements:
- **Data Structures**: Maps for schedules, crew assignments, completions, inspections, and compliance records
- **Access Control**: Role-based authorization for schedulers, crew members, and inspectors
- **State Management**: Comprehensive tracking of cleaning lifecycle from scheduling to inspection
- **Event Logging**: Immutable records for audit and compliance verification

### Key Data Types
- Cleaning schedules with bus IDs, date/time, and crew assignments
- Crew check-ins with timestamps and task assignments
- Completion records with cleaning tasks performed
- Inspection results with pass/fail status and notes
- Compliance documentation with standard adherence

## Business Value

### For Transit Agencies
- Improved fleet sanitation management
- Reduced administrative overhead
- Better compliance tracking
- Enhanced passenger safety

### For Cleaning Crews
- Clear schedule visibility
- Simplified check-in/check-out process
- Performance tracking
- Accountability through digital records

### For Passengers
- Higher sanitation standards
- Visible commitment to cleanliness
- Improved public health safety
- Enhanced travel experience

## Use Cases

1. **Daily Deep Cleaning**: Routine intensive cleaning during overnight maintenance windows
2. **Emergency Sanitation**: Rapid response cleaning after biohazard incidents
3. **Seasonal Deep Cleans**: Comprehensive seasonal maintenance programs
4. **Post-Inspection Remediation**: Follow-up cleaning after failed inspections
5. **New Bus Commissioning**: Initial deep clean before service entry

## Compliance and Security

- Health department regulation compliance tracking
- CDC and APTA sanitation guideline adherence
- Immutable audit trail for regulatory inspections
- Role-based access control for data integrity
- Timestamp verification prevents record tampering

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain development environment
- Node.js and npm for testing

### Installation
```bash
git clone <repository-url>
cd Transit-bus-interior-deep-cleaning-scheduling
npm install
```

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## Contract Interface

### Public Functions
- `create-cleaning-schedule`: Schedule new deep cleaning
- `assign-crew`: Assign cleaning crew to schedule
- `crew-check-in`: Record crew start time
- `complete-cleaning`: Document cleaning completion
- `assign-inspector`: Schedule post-cleaning inspection
- `record-inspection`: Document inspection results
- `update-schedule-status`: Modify schedule state

### Read-Only Functions
- `get-schedule-details`: Retrieve schedule information
- `get-crew-assignment`: View crew details
- `get-completion-record`: Check completion status
- `get-inspection-results`: View inspection outcome
- `get-compliance-status`: Check standards adherence

## Development Roadmap

- [ ] Phase 1: Core scheduling and crew assignment
- [ ] Phase 2: Completion tracking and documentation
- [ ] Phase 3: Inspection system integration
- [ ] Phase 4: Compliance monitoring and reporting
- [ ] Phase 5: Analytics dashboard and performance metrics

## Contributing

Contributions are welcome! Please follow the standard fork-and-pull-request workflow.

## License

MIT License - See LICENSE file for details

## Support

For issues and questions, please open a GitHub issue or contact the development team.

## Acknowledgments

Built with Clarity smart contracts on the Stacks blockchain, enabling transparent and accountable public transit maintenance operations.
