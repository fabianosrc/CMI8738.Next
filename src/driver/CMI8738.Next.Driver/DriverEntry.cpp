// SPDX-License-Identifier: BSD-3-Clause

#include <ntddk.h>

extern "C" DRIVER_INITIALIZE DriverEntry;
extern "C"

NTSTATUS DriverEntry(_In_ PDRIVER_OBJECT DriverObject, _In_ PUNICODE_STRING RegistryPath)
{
    UNREFERENCED_PARAMETER(DriverObject);
    UNREFERENCED_PARAMETER(RegistryPath);

    // The build-only skeleton must never initialize a device.
    return STATUS_NOT_SUPPORTED;
}
