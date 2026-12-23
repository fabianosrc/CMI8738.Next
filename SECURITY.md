# Security Policy

## Overview

CMI8738.Next is committed to developing secure, reliable, and
maintainable software for C-Media CMI8738-based audio hardware.

The project is designed to include components that operate
in kernel mode, where security defects may affect the
confidentiality, integrity, availability, and stability of
the operating system.

Security is considered throughout the software development
lifecycle.

## Supported Versions

CMI8738.Next is currently in the early stages of development.

No official releases are available, and no released versions
are currently supported.

Security reports concerning the current development codebase
are welcome.

A security support matrix will be published when official
releases become available.

Development builds and experimental versions are intended
for controlled testing environments.

## Reporting a Vulnerability

Please report suspected security vulnerabilities privately.

Do not disclose sensitive vulnerability details through:

- Public GitHub issues
- Public pull requests
- Public discussions
- Social media
- Publicly accessible logs or file-sharing services

### Preferred Reporting Channel

Use GitHub's private vulnerability reporting feature when
available.

1. Open the CMI8738.Next repository on GitHub.
2. Navigate to the Security tab.
3. Select Advisories.
4. Select Report a vulnerability.
5. Complete and submit the private report.

If private vulnerability reporting is unavailable, open a
public issue requesting a private security contact without
disclosing any vulnerability details.

### Report Contents

Whenever possible, include the following information:

- A concise description of the vulnerability.
- The affected component.
- The affected version or commit identifier.
- The operating system version and build number.
- The processor architecture.
- Relevant hardware identification.
- Required privileges and preconditions.
- Steps to reproduce the issue in a controlled environment.
- Expected and observed behavior.
- Potential security impact.
- Relevant sanitized diagnostic information.
- Suggested remediation, if available.

Remove credentials, personal information, private keys, and
other sensitive data before submitting diagnostic materials.

Avoid submitting complete memory dumps unless explicitly
requested through an appropriate private channel.

## Security Scope

Security reports may involve any component maintained by
this project.

### Kernel-Mode Driver

Areas of particular interest include:

- Memory safety
- Buffer validation
- Integer arithmetic
- Resource lifetime management
- Device access permissions
- Input and output control requests
- User-mode and kernel-mode communication
- Hardware register access
- Direct memory access (DMA)
- Interrupt handling
- Synchronization and concurrency
- Device initialization and removal
- Power management

### User-Mode Applications

Areas of particular interest include:

- Privilege management
- Input validation
- Driver communication
- Configuration handling
- File and directory permissions
- Sensitive information exposure
- Dependency management

### Build and Distribution

Areas of particular interest include:

- Source code integrity
- Build infrastructure
- Dependency integrity
- Continuous integration workflows
- Driver installation packages
- Code signing
- Release artifact integrity

## Vulnerability Assessment

Reported vulnerabilities will be assessed according to
available evidence and potential impact.

Assessment factors include:

- Exploitability
- Required privileges
- Required user interaction
- Attack complexity
- Confidentiality impact
- Integrity impact
- Availability impact
- Affected configurations
- Availability of mitigations

Industry-standard severity scoring systems, such as the
Common Vulnerability Scoring System (CVSS), may be used
when appropriate.

## Response Process

The project aims to:

1. Acknowledge the vulnerability report.
2. Review the submitted information.
3. Validate the reported behavior.
4. Assess severity and affected components.
5. Develop an appropriate remediation.
6. Validate the correction and check for regressions.
7. Coordinate disclosure and publication when appropriate.

Response and remediation times depend on the severity,
complexity, reproducibility, and available resources.

The project does not currently guarantee specific response
or remediation deadlines.

## Coordinated Disclosure

Please allow reasonable time for investigation, remediation,
and validation before publicly disclosing a vulnerability.

The project aims to coordinate disclosure with the reporter
to reduce unnecessary risk to users.

When appropriate, security advisories may include:

- A vulnerability description
- Affected versions
- Severity assessment
- Available mitigations
- Corrected versions
- Relevant technical references

Reporter acknowledgment may be included with the reporter's
consent.

## Responsible Security Research

Perform security research only on systems and hardware
that you own or have explicit authorization to test.

Use controlled environments with appropriate debugging,
backup, and recovery capabilities.

Avoid activities that may:

- Damage hardware or software.
- Cause unauthorized access.
- Disrupt third-party systems.
- Expose confidential information.
- Compromise the integrity of unrelated systems.

Stop testing if unexpected behavior creates a risk to
other users, systems, or data.

## Third-Party Components

Vulnerabilities originating in third-party components
should also be reported to their respective maintainers
through the appropriate security channels.

The project will evaluate its exposure to affected
dependencies and determine whether additional mitigation
is necessary.

## Security Policy Updates

This policy may be updated as the project evolves,
new components are introduced, and official releases
become available.
