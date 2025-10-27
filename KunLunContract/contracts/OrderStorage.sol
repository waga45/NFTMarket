// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {IOrderStorage} from "./interface/IOrderStorage.sol";
import {RedBlackTreeLibrary,Price} from "./lib/RedBlackTreeLibrary.sol";
import {LibOrder,OrderKey} from "./lib/LibOrder.sol";

contract OrderStorage is Initializable,IOrderStorage{
    //订单资产映射
    mapping(OrderKey => LibOrder.DBOrder) public orders;
    //某个NFT产品的侧价格
    mapping(address =>mapping(LibOrder.Side =>RedBlackTreeLibrary.Tree)) public priceTree;
    //某个NFT产品的侧订单队列 价格-》订单队列
    mapping(address =>mapping(LibOrder.Side=>mapping(Price=>LibOrder.OrderQueue))) public orderQueues;

    function __OrderStorage_init() internal onlyInitializing{

    }

    function __OrderStorage_init_unchained()internal onlyInitializing{
        
    }
    //获取某个NFT产品 指定侧最优价
    function getBestPrice(address collection,LibOrder.Side side) public view returns(Price price) {
        if(side==LibOrder.Side.Bid){
            return priceTree[collection][side].last();
        }else{
            return priceTree[collection][side].first();
        }
    }
    //获取下一个最佳价格
    function getNextBestPrice(address collection,LibOrder.Side side,Price price) public view returns(Price nextPrice){
       if(RedBlackTreeLibrary.isEmpty(price)){
            nextPrice=getBestPrice(collection,side);
       } else{
            nextPrice= side==LibOrder.Side.Bid?priceTree[collection][side].prev(price):priceTree[collection][side].next(price);
       }
    }
    //存储订单 涉及订单，队列，价格映射
    function _addOrder(LibOrder.Order memory order)internal returns(OrderKey orderKey){
        orderKey=LibOrder.orderHash(order);
        if(orders[orderKey].order.maker!=address(0)){
            revert OrderHasExist(orderKey);
        }
        //拿到NFT产品的Side价格树
        RedBlackTreeLibrary.Tree storage sideTree=price[order.nft.collection][order.side];
        if(!priceTree.exists(order.price)){
            priceTree.insert(order.price);
        }
        LibOrder.OrderQueue storage sideOrderQueue=orderQueues[order.nft.collection][order.side][order.price];
        //将订单压入队列
        if(LibOrder.isSentinel(sideOrderQueue.head)){
            orderQueues[order.nft.collection][order.side][order.price]=LibOrder.OrderQueue(
                LibOrder.ORDER_KEY_SENTINEL,LibOrder.ORDER_KEY_SENTINEL
            );
            sideOrderQueue= orderQueues[order.nft.collection][order.side][order.price];
        }
        if(LibOrder.isSentinel(sideOrderQueue.tail)){//这是第一个订单
            sideOrderQueue.head = orderKey;
            sideOrderQueue.tail = orderKey;
            orders[orderKey] = LibOrder.DBOrder(
                order,
                LibOrder.ORDER_KEY_SENTINEL
            );
        }else{
            orders[sideOrderQueue.tail].next=orderKey;//调整上一个订单指定next为当前订单
            orders[orderKey] = LibOrder.DBOrder(
                order,
                LibOrder.ORDER_KEY_SENTINEL
            );
            sideOrderQueue.tail=orderKey;//调整队列最后一个订单key
        }
    }
    //移除订单
    function _removeOrder(LibOrder.Order memory order)  internal returns(OrderKey orderKey){
        //当前价位队列
        LibOrder.OrderQueue storage priceOrderQueue=orderQueues[order.nft.collection][order.side][order.price];
        OrderKey currentOrderKey=LibOrder.orderHash(order);
        orderKey=priceOrderQueue.head;
        OrderKey prevOrderKey;
        bool found;
        while(LibOrder.isNotSentinel(orderKey)&&!found){
           LibOrder.DBOrder memory dbOrder= orders[orderKey];
           if (currentOrderKey==orderKey){
                OrderKey temp = orderKey;
                if(OrderKey.unwrap(priceOrderQueue.head)==OrderKey.unwrap(orderKey)){
                    priceOrderQueue.head=dbOrder.next;
                }else{
                   orders[prevOrderKey].next = dbOrder.next; 
                }
                if(OrderKey.unwrap(priceOrderQueue.tail)==OrderKey.unwrap(orderKey)){
                    priceOrderQueue.tail=prevOrderKey;
                }
                prevOrderKey=orderKey;
                orderKey=dbOrder.next;
                delete orders[temp];
                found=true;
           }else{
                prevOrderKey=orderKey;
                orderKey=dbOrder.next;
           }
        }
        if(found){
            //如果该价位订单全部移除，将该价位从价格树中移除
            if(LibOrder.isSentinel(priceOrderQueue.head)){
                delete orderQueues[order.nft.collection][order.side][order.price];
                RedBlackTreeLibrary.Tree storage tree= priceTree[order.nft.collection][order.side];
                if(tree.exist(order.price)){
                    tree.remove(order.price);
                }
            }
        }else{
            revert("not found order");
        }
    }

    //获取订单
    function getOrder(address collection,uint256 tokenId,LibOrder.Side side,uint256 count,Price price,OrderKey firstOrderKey) external view returns(LibOrder.Order[] memory resultOrders, OrderKey nextOrderKey) {
        resultOrders = new LibOrder.Order[](count);
        if(RedBlackTreeLibrary.isEmpty(price)){
            price= getBestPrice(collection, side);
        }else{
            if (LibOrder.isSentinel(firstOrderKey)) {
                price = getNextBestPrice(collection, side, price);
            }
        }
        uint256 i;
        while(RedBlackTreeLibrary.isNotEmpty(price)&&i<count){
            LibOrder.OrderQueue memory orderQueue=orderQueues[collection][side][price];
            OrderKey orderKey = orderQueue.head;
            if (LibOrder.isNotSentinel(firstOrderKey)) {
                    
            }
        }
    }
}