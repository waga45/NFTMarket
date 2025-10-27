// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

library LibPayInfo{
    uint128 public constant TOTAL_SHARE=1000;
    uint128 public constant MAX_PROTOCOL_SHARE=1000;
    bytes32 public constant TYPE_PAYINFO_HASH=keccak256("PayInfo(address receiver,address share)");

    struct PayInfo{
        address payable receiver;
        uint128 share;
    }

    function hash(PayInfo memory info) internal pure returns(bytes32) {
        return keccak256(abi.encode(TYPE_PAYINFO_HASH,info.receiver,info.share));
    }
}