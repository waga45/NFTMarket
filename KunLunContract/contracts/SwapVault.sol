// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {LibTransferSafeUpgradeable, IERC721} from "./lib/LibTransferSafeUpgradeable.sol";
import "./interface/ISwapVault.sol";
import {OrderKey} from "./lib/LibOrder.sol";

contract SwapVault is ISwapVault,OwnableUpgradeable{
    using LibTransferSafeUpgradeable for address;
    using LibTransferSafeUpgradeable for IERC721;
    address public orderBook;
    //映射到订单资产
    mapping(OrderKey=>uint256) public ethBalance;
    //nft tokenId
    mapping(OrderKey=>uint256) public nftBalance;

    modifier onlyOrderBooking(){
        require(msg.sender==orderBook,"SV check failed");
        _;
    }
    function initilize() public initializer{
        __Ownable_init(_msgSender());
    }

    function __SwapVault_init_unchained() onlyInitializing() {
        
    }

    //设置代理地址
    function setOrderBook(address _orderBook) public onlyOwner(){
        require(_orderBook!=address(0));
        orderBook=_orderBook;
    }

    //查询订单资产
    function balanceOf(OrderKey orderKey) external view returns(uint256 ethAmount,uint256 tokenId){
        ethAmount=ethBalance[orderKey];
        tokenId=nftBalance[orderKey];
    }

    //充值ETH资产
    function depositETH(OrderKey orderKey,uint256 amount) external payable onlyOrderBooking{
        require(amount>0);
        ethBalance[orderKey]+=amount;
    }

    //充值NFT资产
    function depsoitNFT(OrderKey orderKey, address from, address collecton, uint256 tokenId)external onlyOrderBooking{
        require(!LibOrder.isSentinel(orderKey),"illage orderkey");
        require(tokenId>0,"tokenId is 0");
        IERC721(collecton).safeTransferNFT(from,address(this),tokenId);
        nftBalance[orderKey]=tokenId;
    }
    //提现
    function withdrawETH(OrderKey orderKey,uint256 amount,address to) external onlyOrderBooking{
        require(amount>0);
        require(ethBalance[orderKey]>=amount,"insufficient balance");
        ethBalance[orderKey]-=amount;
        to.safeTransferETH(amount);
    }
    //提现NFT资产
    function withdrawNFT(OrderKey orderKey,address collection,uint256 tokenId,address to) external onlyOrderBooking{
        require(tokenId>0,"tokenId is 0");
        require(nftBalance[orderKey]==tokenId,"tokenId not match");
        delete nftBalance[orderKey];
        IERC721(collection).safeTransferNFT(address(this),to,tokenId);
    }
    //编辑
    function editNFT(OrderKey oldOrderKey,OrderKey newOrderKey)external onlyOrderBooking {
        require(oldOrderKey!=newOrderKey,"oldOrderKey equal newOrderKey");
        require(nftBalance[oldOrderKey]>0,"oldOrderKey not exist");
        nftBalance[newOrderKey]=nftBalance[oldOrderKey];
        delete nftBalance[oldOrderKey];
    }

    //编辑订单ETH
    function editETH(
        OrderKey oldOrderKey,
        OrderKey newOrderKey,
        uint256 oldAmount, 
        uint256 newAmount,
        address to) external payable onlyOrderBooking{
            ethBalance[oldOrderKey]=0;
            if (oldAmount>newAmount){
                ethBalance[newOrderKey]=newAmount;
                //把多的钱退回去
                to.safeTransferETH(oldAmount-newAmount);
            }else if (oldAmount<newAmount){
                //更新新传入金额小于之前
                require(msg.value >= newAmount - oldAmount,"HV: not match newETHAmount");
                ethBalance[newOrderKey]=oldAmount+msg.value;
            }else{
                //更新新传入金额等于之前
                ethBalance[newOrderKey]=newAmount;
            }
    }
    //需要存在
    function onERC721Received(
        address,
        address,
        uint256,
        bytes memory
    ) public virtual returns (bytes4) {
        return this.onERC721Received.selector;
    }
    //避免收到钱
    receive() external payable {}

    uint256[50] private __gap;

}