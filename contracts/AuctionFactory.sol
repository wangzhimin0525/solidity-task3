// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8;

import "@openzeppelin/contracts/proxy/Clones.sol";
// import "./Auction.sol";

// 拍卖工厂合约
// 使用克隆模式创建拍卖合约实例
contract AuctionFactory {
    using Clones for address;

    // 拍卖逻辑合约地址
    address public implementation; 
    address public admin;
    address[] public allAuctions;

    event NewAuction(address indexed auction, address indexed creator);

    constructor(address _implementation) {
        implementation = _implementation;
        admin = msg.sender;
    }

    /**
     * @dev 创建新的拍卖合约实例
     */
    function createAuction() external returns (address) {
        require(msg.sender == admin, "Only admin");
        address auction = implementation.clone();
        allAuctions.push(auction);
        emit NewAuction(auction, msg.sender);
        return auction;
    }

    /**
     * @dev 获取所有拍卖合约
     */
    function getAllAuctions() external view returns (address[] memory) {
        return allAuctions;
    }
}