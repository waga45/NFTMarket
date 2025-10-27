// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;
import {Price} from "./RedBlackTreeLibrary.sol";
type OrderKey is bytes32;

library LibOrder{
    enum Side{
        List,
        Bid
    }
    struct NftInfo{
        uint256 tokenId;
        address collection;
    }
    struct Asset{
        uint256 tokenId;
        address collection;
        uint128 amount;
    }

    struct Order {
        Side side;
        address maker;
        Price price;
        Asset nft;
        uint64 expire;
        uint64 salt;
    }
    struct DBOrder{
        Order order;
        OrderKey next;
    }
    struct OrderQueue{
        OrderKey head; //第一笔订单
        OrderKey tail;// 最后一笔订单
    }
    struct EditOrder{
        OrderKey orderKey;
        Order order;
    }

    struct MatchOrders{
        Order sellOrder;
        Order buyOrder;
    }

    OrderKey public constant ORDER_KEY_SENTINEL=OrderKey.wrap(0x0);
    bytes32 public constant ASSET_TYPE_HASH=keccak256("Asset(uint256 tokenId,address collection,uint128 amount)");
    bytes32 public constant ORDER_TYPE_HASH=keccak256("Order(uint8 side,address maker,uint128 price,Asset nft,uint64 expire,uint64 salt)Asset(uint256 tokenId,address collection,uint128 amount)");
    //get asset hash value
    function assetHash(Asset memory asset) internal pure returns(bytes32){
        return keccak256(abi.encode(ASSET_TYPE_HASH,asset.tokenId,asset.collection,asset.amount));
    }
    //get order hash value
    function orderHash(Order memory order) internal pure returns(bytes32) {
       return OrderKey.wrap(
        keccak256(abi.encodePacked(
            ORDER_TYPE_HASH,
            order.side,
            order.maker,
            order.price,
            order.nft,
            order.expire,
            order.salt
        ))
       );
    }

    function isSentinel(OrderKey orderKey) internal pure returns(bool){
        return OrderKey.unwrap(orderKey)==OrderKey.unwrap(ORDER_KEY_SENTINEL);
    }

    function isNotSentinel(OrderKey orderKey) internal pure returns(bool){
        return !isSentinel(orderKey);
    }
}
