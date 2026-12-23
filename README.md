# CMI8738.Next

CMI8738.Next is an independent, open-source project dedicated to
developing a modern Windows audio driver and a companion control
center for sound cards based on the C-Media CMI8738 chipset.

The project aims to provide a maintainable, reliable, and secure
software foundation for legacy audio hardware on modern Windows
operating systems.

## Project Status

This project is in the early stages of development.

The current focus is on establishing the repository structure,
engineering standards, and technical foundations.

No installable driver or application is currently available.

## Goals

- Develop a modern Windows audio driver for the CMI8738 chipset.
- Provide audio playback and recording capabilities.
- Implement hardware-specific audio controls.
- Develop a dedicated desktop control center.
- Improve maintainability, reliability, and security.
- Establish automated testing and continuous integration.
- Provide comprehensive technical documentation.

## Target Platforms

| Operating System | Architecture | Status |
|------------------|--------------|---------|
| Windows 10       | x64          | Planned |
| Windows 11       | x64          | Planned |

Hardware and operating system compatibility will be documented
as development and validation progress.

## Planned Technology Stack

### Audio Driver

- C++17
- Windows Driver Kit (WDK)
- Windows Driver Model (WDM)
- Port Class (PortCls)
- WaveRT

### Control Center

- C#
- .NET 10
- Windows Presentation Foundation (WPF)
- Model-View-ViewModel (MVVM)

## Engineering Principles

- Security by Design
- Least Privilege
- Defensive Programming
- Separation of Concerns
- Clean Code
- SOLID Principles
- Simplicity and Maintainability
- Automated Testing
- Evidence-Based Engineering

## Development and Testing

Kernel-mode driver development requires controlled testing
environments.

Experimental drivers should be tested on dedicated systems
with appropriate debugging and recovery capabilities.

Build instructions, development requirements, and testing
procedures will be published as the implementation progresses.

## Disclaimer

CMI8738.Next is an independent community project.

It is not affiliated with, endorsed by, or sponsored by
C-Media Electronics Inc. or Microsoft Corporation.

All trademarks belong to their respective owners.

## License

Unless otherwise stated, this project is licensed under
the BSD 3-Clause License.

See the [LICENSE](LICENSE) file for details.

The [Code of Conduct](CODE_OF_CONDUCT.md) is licensed
separately under the
[Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/).

Third-party materials remain subject to their respective
licenses.
