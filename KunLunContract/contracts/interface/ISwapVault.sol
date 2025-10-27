// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;
import {LibOrder, OrderKey} from "../lib/LibOrder.sol";

interface ISwapVault{
    //查询订单的余额 ETH
    function balanceOf(OrderKey orderKey) external view returns(uint256 ethAmount,uint256 tokenId);
    //充值ETH到订单对应资产
    function depositETH(OrderKey orderKey,uint256 amount) external payable;
    //充值NFT资产
    function depsoitNFT(OrderKey orderKey,address from,address collecton,utin256 tokenId) external;
    //订单ETH资产提现
    function withdrawETH(OrderKey orderKey,uint256 amount,address to) external;
    //提现转移NFT到指定账户
    function withdrawNFT(OrderKey orderKey,address collection,uint256 tokenId,address to) external;
    //编辑
    function editNFT(OrderKey oldOrderKey,OrderKey newOrderKey)external;
    //编辑订单ETH资产
    function editETH(OrderKey oldOrderKey,OrderKey newOrderKey,uint256 oldAmount,uint256 newAmount,address to) external payable;
    //批量转移NFT
    function batchTransferERC721(LibOrder.NftInfo[] calldata assets,address to)external;
    //单个转移NFT
    function transferERC721(LibOrder.Asset calldata asset,address from,address to) external;
}