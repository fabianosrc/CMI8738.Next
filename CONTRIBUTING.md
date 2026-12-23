# Contributing to CMI8738.Next

Thank you for your interest in contributing to CMI8738.Next.

This document describes the engineering principles, development
practices, and contribution requirements for the project.

## Project Scope

CMI8738.Next is an independent open-source project focused on
developing a Windows audio driver and a companion control center
for sound cards based on the C-Media CMI8738 chipset.

The initial target platforms are:

- Windows 10 x64
- Windows 11 x64

Support for additional architectures or operating systems
requires technical evaluation and project approval.

## Language

English is the official language of the project.

Use English for:

- Source code identifiers
- Code comments
- Documentation
- Commit messages
- Issues
- Pull requests
- Technical discussions

## Engineering Principles

Contributions should follow these principles:

- Clean Code
- SOLID
- Keep It Simple (KISS)
- Don't Repeat Yourself (DRY)
- You Aren't Gonna Need It (YAGNI)
- Separation of Concerns
- Security by Design
- Zero Trust
- Least Privilege
- Defensive Programming

Apply these principles with engineering judgment.

Favor readable, maintainable solutions over unnecessary
abstractions, speculative features, and premature optimization.

## Before You Start

Before implementing a change:

1. Review the existing documentation and source code.
2. Check for related issues and pull requests.
3. Clearly identify the problem being addressed.
4. Evaluate the impact on existing functionality.
5. Discuss significant architectural changes before implementation.

Keep contributions focused on a single purpose.

## Development Guidelines

### General

- Follow the repository's formatting conventions.
- Respect the existing .editorconfig and .gitattributes files.
- Use descriptive and consistent identifiers.
- Keep functions and classes focused on clear responsibilities.
- Avoid unnecessary dependencies.
- Handle errors explicitly.
- Document non-obvious technical decisions.
- Remove temporary debugging code before submission.
- Avoid unrelated formatting changes.
- Do not commit generated build artifacts or personal settings.

### Kernel-Mode Driver

Kernel-mode contributions require particular attention to
correctness, security, and system stability.

- Validate all externally supplied input.
- Validate buffer sizes, offsets, and arithmetic operations.
- Respect interrupt request level (IRQL) requirements.
- Manage memory allocation and resource ownership explicitly.
- Follow the documented lifetime of kernel objects.
- Account for concurrency and synchronization requirements.
- Validate hardware register access and DMA operations.
- Handle initialization failures and partial resource allocation.
- Support safe resource cleanup and device removal.
- Avoid undocumented kernel interfaces.
- Avoid unnecessary architecture-specific assumptions.

Changes affecting hardware behavior must include a technical
justification and relevant validation evidence.

### User-Mode Applications

- Maintain a clear separation between presentation and logic.
- Follow the project's established architectural patterns.
- Validate data received from external sources.
- Handle driver communication failures gracefully.
- Avoid blocking the user interface.
- Request only the privileges required for each operation.
- Avoid exposing sensitive information through logs or messages.

## Security

Treat all data crossing trust boundaries as untrusted.

Security-sensitive changes require additional review, particularly
when they involve:

- User-mode and kernel-mode communication
- Device access permissions
- Memory management
- Hardware register access
- Direct memory access (DMA)
- Input and output control requests
- Installation and update mechanisms

Never commit credentials, private keys, signing certificates
containing private keys, or other sensitive information.

Do not disclose potential vulnerabilities in public issues or
pull requests. Use a private reporting channel when available.

## Testing and Validation

Contributors are responsible for validating their changes.

Depending on the scope of the contribution, validation may include:

- Compilation checks
- Unit tests
- Integration tests
- Regression tests
- Static analysis
- Hardware validation
- Performance measurements

Document the relevant test environment, test procedures,
results, and known limitations.

Clearly identify any validation that could not be performed.

Experimental kernel-mode drivers must be tested in controlled
environments with appropriate debugging and recovery capabilities.

## Performance

Performance-related changes should be supported by reproducible
measurements whenever practical.

Include the following information when applicable:

- Baseline measurements
- Test environment
- Measurement methodology
- Results before and after the change
- Potential trade-offs

Avoid optimization based solely on assumptions.

## Third-Party Code and Licensing

Only contribute code and materials that you have the right
to submit.

When introducing third-party code:

- Identify the original source.
- Document the applicable license.
- Preserve required copyright and attribution notices.
- Verify license compatibility before integration.
- Explain why the dependency or code is necessary.

Do not submit proprietary source code, confidential documentation,
or materials obtained without authorization.

## Commit Guidelines

This project follows the Conventional Commits specification.

Use the following format:

`<type>(<optional scope>): <description>`

Common commit types include:

| Type | Purpose |
|------|---------|
| feat | Introduce new functionality |
| fix | Correct a defect |
| docs | Update documentation |
| style | Change formatting without changing behavior |
| refactor | Restructure code without changing behavior |
| perf | Improve performance |
| test | Add or update tests |
| build | Modify build configuration or dependencies |
| ci | Update continuous integration workflows |
| chore | Perform repository maintenance |
| revert | Revert a previous commit |

Commit messages should:

- Use English.
- Use the imperative mood.
- Keep the subject concise.
- Avoid a trailing period in the subject.
- Separate the subject and body with a blank line.
- Explain the motivation for non-trivial changes.
- Keep each commit focused on a single logical change.

Examples:

- `feat(driver): initialize PCI device resources`
- `fix(driver): release resources after initialization failure`
- `test(driver): add buffer validation tests`
- `docs: document the driver architecture`
- `build: configure the Windows driver toolchain`

## Pull Requests

Each pull request should include:

- A clear description of the change.
- The problem or requirement being addressed.
- Relevant implementation decisions.
- Testing and validation results.
- Known limitations and potential risks.
- References to related issues, when applicable.

Keep pull requests small enough for effective review.

Avoid combining unrelated features, refactoring, and formatting
changes in a single pull request.

## Code Review

All contributions are subject to review.

Reviews may evaluate:

- Functional correctness
- Security
- Reliability
- Readability
- Maintainability
- Performance
- Hardware compatibility
- Test coverage
- Licensing compliance

Address review findings before requesting final approval.

## Documentation

Update relevant documentation whenever a change affects:

- Public interfaces
- Hardware support
- Build requirements
- Installation procedures
- Configuration
- Security behavior
- User-visible functionality

Documentation must accurately reflect the implementation.

Clearly distinguish planned functionality from implemented
and validated functionality.

## License

Unless otherwise explicitly agreed, contributions are
licensed under the same license that applies to the
files being modified.

Contributions to the project's source code and documentation
are generally governed by the BSD 3-Clause License.

See the [LICENSE](LICENSE) file for details.

Contributions to the [Code of Conduct](CODE_OF_CONDUCT.md)
are governed by the
[Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/).

Third-party materials must comply with their respective
licenses and the project's licensing requirements.
