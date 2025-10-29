// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {ContextUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/ContextUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {ReentrancyGuardUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";
import {PausableUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";
import {LibTransferSafeUpgradeable,IERC20,IERC721} from "./lib/LibTransferSafeUpgradeable.sol";
import {LibPayInfo} from "./lib/LibPayInfo.sol";
import {IOrderBooking,Price,LibOrder, OrderKey} from "./interface/IOrderBooking.sol";
import {OrderStorage} from "./OrderStorage.sol";
import {OrderValidator} from "./OrderValidator.sol";
import {ISwapVault} from "./interface/ISwapVault.sol";

contract OrderBooking is IOrderBooking,Initializable,ContextUpgradeable,OwnableUpgradeable,ReentrancyGuardUpgradeable,PausableUpgradeable {
    using LibTransferSafeUpgradeable for address;
    using LibTransferSafeUpgradeable for IERC721;
    address private immutable self =address(this); //just deploy run once
    address private vault;
    modifier onlyDelegateCall(){
        _onlyDelegateCall();
        _;
    }
    //init 
    function initialize(address _vault,string memory EIP712Name,string memory EIP712Version) public initializer{
        __OrderBooking_init(_vault,EIP712Name,EIP712Version);
    }
  
    function __OrderBooking_init(address _vault,string memory EIP712Name,string memory EIP712Version) internal onlyInitializing{
        __Context_init();
        __Ownable_init(_msgSender());
        __ReentrancyGuard_init();
        __Pausable_init();
        __OrderBooking_init_unchained(_vault,EIP712Name,EIP712Version);
    }
    //本合约初始化
    function __OrderBooking_init_unchained(address _vault,string memory EIP712Name,string memory EIP712Version) internal onlyInitializing{
        OrderStorage.__OrderStorage_init();
        OrderValidator.__OrderValidator_init(EIP712Name, EIP712Version);
        setVault(_vault);
    }

    function _onlyDelegateCall() priavte view {
        //address(this) is delegate contract
        require(address(this) != self);
    }
     function setVault(address newVault) public onlyOwner {
        require(newVault != address(0), "HD: zero address");
        _vault = newVault;
    }

    //挂单
    function makeOrders(LibOrder.Order[] calldata orders) public payable override whenNotPaused nonReentrant returns (LibOrder.OrderKey[] memory newOrderKeys){
        uint256 len=orders.length;
        require(len>0);
        LibOrder.OrderKey[] memory orderKeys=new LibOrder.OrderKey[]();
        for(uint256 i=0;i<len;i++){
            LibOrder.Order memory order= order=orders[i];
            if(order.maker==_msgSender()&&Price.unwrap(order.price)>0&&order.expire>block.timestamp){
               OrderKey tempOrderKey=LibOrder.orderHash(order);
               if(order.side==LibOrder.Side.List){
                    //卖单侧，把NFT 转到资金账户
                    
               }else{
                    //买单侧

               }
               orderKeys.push(tempOrderKey);

            }
        }
    }
    

}
