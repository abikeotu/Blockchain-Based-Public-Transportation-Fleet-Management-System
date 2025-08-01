# Blockchain-Based Public Transportation Fleet Management System

A comprehensive smart contract system for managing and optimizing public transportation fleets using blockchain technology. This system provides transparent, immutable tracking and optimization of bus and train operations.

## System Overview

This fleet management system consists of five interconnected smart contracts that handle different aspects of public transportation operations:

### 1. Bus Maintenance Scheduling Contract (`bus-maintenance.clar`)
- Predicts vehicle maintenance needs based on mileage, usage patterns, and component age
- Prevents breakdowns through proactive scheduling
- Tracks maintenance history and costs
- Manages maintenance crew assignments

### 2. Route Efficiency Optimization Contract (`route-optimization.clar`)
- Analyzes ridership patterns and traffic conditions
- Dynamically adjusts bus and train routes for maximum efficiency
- Tracks route performance metrics
- Manages schedule modifications

### 3. Fuel Consumption Monitoring Contract (`fuel-monitoring.clar`)
- Tracks real-time fuel usage across the entire fleet
- Identifies vehicles with poor fuel efficiency
- Monitors fuel costs and budget allocation
- Provides efficiency improvement recommendations

### 4. Driver Performance Evaluation Contract (`driver-performance.clar`)
- Monitors driver safety records and performance metrics
- Tracks on-time performance, fuel efficiency, and safety incidents
- Provides feedback and training recommendations
- Manages driver certifications and evaluations

### 5. Accessibility Compliance Tracking Contract (`accessibility-compliance.clar`)
- Ensures all vehicles meet ADA and disability accommodation requirements
- Tracks wheelchair accessibility, audio/visual announcements
- Monitors compliance violations and remediation
- Manages accessibility equipment maintenance

## Key Features

- **Transparent Operations**: All fleet data is stored on-chain for public accountability
- **Predictive Maintenance**: AI-driven maintenance scheduling prevents costly breakdowns
- **Dynamic Route Optimization**: Real-time route adjustments based on demand and conditions
- **Performance Analytics**: Comprehensive tracking of all fleet performance metrics
- **Compliance Monitoring**: Automated tracking of regulatory and accessibility requirements

## Technical Architecture

### Data Types
- Vehicle records with comprehensive metadata
- Driver profiles with performance history
- Route data with efficiency metrics
- Maintenance schedules and history
- Compliance tracking records

### Access Control
- Fleet managers can update vehicle and route data
- Maintenance supervisors can schedule and complete maintenance
- Drivers can update trip and performance data
- Public can view transparency reports

### Error Handling
- Comprehensive error codes for all operations
- Input validation for all contract functions
- Safe arithmetic operations to prevent overflow

## Installation

1. Install Clarinet CLI
2. Clone this repository
3. Run tests: `npm test`
4. Deploy contracts: `clarinet deploy`

## Usage

Each contract provides specific functionality for fleet management:

- Use `bus-maintenance.clar` for scheduling and tracking vehicle maintenance
- Use `route-optimization.clar` for analyzing and optimizing transportation routes
- Use `fuel-monitoring.clar` for tracking fuel consumption and efficiency
- Use `driver-performance.clar` for evaluating driver performance
- Use `accessibility-compliance.clar` for ensuring ADA compliance

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Contract deployment and initialization
- All public functions with various inputs
- Error conditions and edge cases
- Integration between contract functions

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details

