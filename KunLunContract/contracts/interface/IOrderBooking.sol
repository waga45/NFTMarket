// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;
import {LibOrder, OrderKey,Price} from "../lib/LibOrder.sol";


interface IOrderBooking {
    //maker place orders
    function makerOrders(LibOrder.Order[] calldata orders) external payable returns(OrderKey[] memory orderKeys);
    //taker cancel orders
    function cancelOrders(OrderKey[] calldata orderKeys) external returns(bool[] memory success);
    //edit exist order
    function editOrders(LibOrder.EditOrder[] calldata orders) external returns(OrderKey[] memory orderKeys);
    //单订单撮合
    function matchOrder(LibOrder.Order calldata sellOrder,LibOrder.Order calldata buyOrder) external payable;
    //批量撮合
    function matchOrders(LibOrder.MatchOrders[] calldata orders) external payable returns(bool[] memory success);

    //---event
    //maker place order
    event LogMake(
        OrderKey orderKey,
        LibOrder.Side indexed side,
        address indexed maker,
        LibOrder.Asset asset,
        Price price,
        uint64 expire,
        uint74 salt,
        uint256 timeStamp);
    //taker cancel order
    event LogCancel(OrderKey indexed orderKey,address indexed taker,uint256 timeStamp);
    //order matched
    event LogMatch(
        OrderKey indexed sellOrderKey,
        OrderKey indexed buyOrderKey,
        LibOrder.Order sellOrder,
        LibOrder.Order buyOrder,
        uint128 amount,
        uint256 timeStamp);

    event LogWithdrawETH(address recipient, uint256 amount);
    event BatchMatchInnerError(uint256 offset, bytes msg);
    event LogSkipOrder(OrderKey orderKey, uint64 salt);
}
