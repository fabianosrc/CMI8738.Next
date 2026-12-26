// SPDX-License-Identifier: BSD-3-Clause

#pragma once

#include <cstdint>

namespace Cmi8738::Dma
{
    constexpr std::uint64_t MaximumAddress32 = 0xFFFFFFFFULL;

    [[nodiscard]] constexpr bool Fits32BitAddressRange(
        std::uint64_t address,
        std::uint64_t length) noexcept
    {
        return address <= MaximumAddress32
            && length != 0
            && length - 1 <= MaximumAddress32 - address;
    }
}
