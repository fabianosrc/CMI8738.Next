#include "pch.h"
#include "CppUnitTest.h"
#include "DmaAddressRange.hpp"

using namespace Microsoft::VisualStudio::CppUnitTestFramework;

namespace Cmi8738::Tests
{
    TEST_CLASS(DmaAddressRangeTests)
    {
    public:

        TEST_METHOD(AcceptsRangeEndingAtMaximumAddress)
        {
            constexpr std::uint64_t address = 0xFFFFF000ULL;
            constexpr std::uint64_t length  = 4096;

            Assert::IsTrue(Dma::Fits32BitAddressRange(address, length));
        }

        TEST_METHOD(RejectsRangeCrossingMaximumAddress)
        {
            constexpr std::uint64_t address = 0xFFFFF000ULL;
            constexpr std::uint64_t length  = 4097;

            Assert::IsFalse(Dma::Fits32BitAddressRange(address, length));
        }

        TEST_METHOD(RejectsAddressAbove32BitLimit)
        {
            constexpr std::uint64_t address = 0x100000000ULL;
            constexpr std::uint64_t length  = 1;

            Assert::IsFalse(Dma::Fits32BitAddressRange(address, length));
        }

        TEST_METHOD(RejectsZeroLength)
        {
            constexpr std::uint64_t address = 0x1000ULL;
            constexpr std::uint64_t length  = 0;

            Assert::IsFalse(Dma::Fits32BitAddressRange(address, length));
        }

        TEST_METHOD(AcceptsSingleByteAtMaximumAddress)
        {
            constexpr std::uint64_t address = 0xFFFFFFFFULL;
            constexpr std::uint64_t length  = 1;

            Assert::IsTrue(Dma::Fits32BitAddressRange(address, length));
        }

        TEST_METHOD(AcceptsEntire32BitNumericRange)
        {
            constexpr std::uint64_t address = 0;
            constexpr std::uint64_t length  = 0x100000000ULL;

            Assert::IsTrue(Dma::Fits32BitAddressRange(address, length));
        }

        TEST_METHOD(RejectsLengthExceeding32BitRange)
        {
            constexpr std::uint64_t address = 0;
            constexpr std::uint64_t length  = 0x100000001ULL;

            Assert::IsFalse(Dma::Fits32BitAddressRange(address, length));
        }

        TEST_METHOD(RejectsOverflowSizedLength)
        {
            constexpr std::uint64_t address = 0x1000ULL;
            constexpr std::uint64_t length  = 0xFFFFFFFFFFFFFFFFULL;

            Assert::IsFalse(Dma::Fits32BitAddressRange(address, length));
        }
    };
}
