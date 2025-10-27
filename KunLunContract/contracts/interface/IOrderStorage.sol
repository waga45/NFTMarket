// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;
import {LibOrder, OrderKey,Price} from "../lib/LibOrder.sol";

interface IOrderStorage{
    function getOrder(address collection,uint256 tokenId,LibOrder.Side side,uint256 count,Price price,OrderKey firstOrderKey) external view returns(LibOrder.Order[] memory resultOrders, OrderKey nextOrderKey);
    
    function getBestOrder(address collection,uint256 tokenId,LibOrder.Side side) external view returns(LibOrder.Order memory orderResult);

    //errors

    error OrderHasExist(OrderKey orderkey);
}