// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library Jec63SuperEnterprise {
    uint64 constant SIGN_SAFE_MASK = 0x7FFFFFFFFFFFFFFF;

    error HeaderOutOfRange(uint8 headerBits);
    error InvalidTimestampField();

    function pack(
        uint8 headerBits,
        uint8 centuryCode,
        uint8 year,
        uint8 month,
        uint8 day,
        uint8 hourUtc,
        uint8 minute,
        uint8 second,
        uint32 microsecond
    ) internal pure returns (uint64) {
        if (headerBits > 63) revert HeaderOutOfRange(headerBits);
        if (centuryCode > 15 || year > 99 || month < 1 || month > 12 || day < 1 || day > 31) {
            revert InvalidTimestampField();
        }
        if (hourUtc > 23 || minute > 59 || second > 59 || microsecond > 999999) {
            revert InvalidTimestampField();
        }

        uint64 packed = (uint64(headerBits & 0x3F) << 57) |
            (uint64(centuryCode & 0x0F) << 53) |
            (uint64(year & 0x7F) << 46) |
            (uint64(month & 0x0F) << 42) |
            (uint64(day & 0x1F) << 37) |
            (uint64(hourUtc & 0x1F) << 32) |
            (uint64(minute & 0x3F) << 26) |
            (uint64(second & 0x3F) << 20) |
            uint64(microsecond & 0xFFFFF);

        return packed & SIGN_SAFE_MASK;
    }

    function unpackHeader(uint64 packed) internal pure returns (uint8) {
        return uint8((packed >> 57) & 0x3F);
    }

    function unpackMicrosecond(uint64 packed) internal pure returns (uint32) {
        return uint32(packed & 0xFFFFF);
    }
}
