// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";


contract Auction is Initializable, UUPSUpgradeable {

    struct AuctionInfo {
        // 卖家
        address seller;
        // 拍卖持续时间
        uint256 duration;
        // 起始价格
        uint256 startPrice;
        // 开始时间
        uint256 startTime;
        // 是否结束
        bool ended;
        // 最高出价者
        address highestBidder;
        // 最高价格
        uint256 highestBid;

        // NFT合约地址
        address nftContract;
        // NFT ID
        uint256 tokenId;
        // 资产类型 0x0 地址表示ETH，其他地址表示ERC20
        address tokenAddress;
    }

    // 状态变量
    mapping(uint256 => AuctionInfo) public auctions;
    // 下一个拍卖ID
    uint256 public nextAuctionId;   
    // 管理员地址
    address public admin;

    // Chainlink 价格预言机映射
    mapping(address => AggregatorV3Interface) public priceFeeds;

    event AuctionCreated(uint256 indexed auctionId, address indexed seller, address nftContract, uint256 tokenId);

    event BidPlaced(uint256 indexed auctionId, address indexed bidder, uint256 amount);

    event AuctionEnded(uint256 indexed auctionId, address indexed winner, uint256 amount);

    function initialize() initializer public {
        admin = msg.sender;
    }

    function setPriceFeed(address tokenAddress, address _priceFeed) public {
        require(msg.sender == admin, "Only admin can set price feed");
        priceFeeds[tokenAddress] = AggregatorV3Interface(_priceFeed);
    }

    function getLatestPrice(address tokenAddress) public view returns (int) {
        AggregatorV3Interface priceFeed = priceFeeds[tokenAddress];
        // prettier-ignore
        (
            /* uint80 roundId */,
            int256 answer,
            /*uint256 startedAt*/,
            /*uint256 updatedAt*/,
            /*uint80 answeredInRound*/
        ) = priceFeed.latestRoundData();
        return answer;
    }

    // 创建拍卖
    function createAuction(uint256 _duration, uint256 _startPrice, address _nftAddress, uint256 _tokenId) public {
        // 只有管理员可以创建拍卖
        require(msg.sender == admin, "Only admin can create auction");
        require(_duration >= 10, "Duration must be greater than 10 seconds");
        require(_startPrice > 0, "Start price must be greater than 0");

        // 转移NFT到合约
        IERC721(_nftAddress).approve(address(this), _tokenId);

        uint256 auctionId = nextAuctionId++;
        auctions[auctionId] = AuctionInfo({
            seller: msg.sender,
            duration: _duration,
            startPrice: _startPrice,
            startTime: block.timestamp,
            ended: false,
            highestBidder: address(0),
            highestBid: 0,
            nftContract: _nftAddress,
            tokenId: _tokenId,
            tokenAddress: address(0) // 默认 ETH
        });

        emit AuctionCreated(auctionId, msg.sender, _nftAddress, _tokenId);
    }

    // 竞拍
    function placeBid(uint256 _auctionID, uint256 amount, address _tokenAddress) public payable {
        AuctionInfo storage auction = auctions[_auctionID];
        // 判断当前拍卖是否结束
        require(!auction.ended && auction.startTime + auction.duration > block.timestamp, "Auction has ended");
        // 判断出价是否大于当前最高出价
        uint payValue;
        if (_tokenAddress != address(0)) {
            // 处理 ERC20
            // 检查是否是 ERC20 资产
            payValue = amount * uint(getLatestPrice(_tokenAddress));
        } else {
            // 处理 ETH
            amount = msg.value;
            payValue = amount * uint(getLatestPrice(address(0)));
        }
        
        uint startPriceValue = auction.startPrice * uint(getLatestPrice(auction.tokenAddress));

        uint highestBidValue = auction.highestBid * uint(getLatestPrice(auction.tokenAddress));

        require(payValue >= startPriceValue && payValue > highestBidValue, "Bid must be higher than the current highest bid");

        // 转移 ERC20 到合约
        if (_tokenAddress != address(0)) {
            IERC20(_tokenAddress).transferFrom(msg.sender, address(this), amount);
        }

        // 退还前最高价
        if (auction.highestBid > 0) {
            if (auction.tokenAddress == address(0)) {
                // auction.tokenAddress = _tokenAddress;
                payable(auction.highestBidder).transfer(auction.highestBid);
            } else {
                // 退回之前的ERC20
                IERC20(auction.tokenAddress).transfer(auction.highestBidder, auction.highestBid);
            }
        }

        auction.tokenAddress = _tokenAddress;
        auction.highestBid = amount;
        auction.highestBidder = msg.sender;

        emit BidPlaced(_auctionID, msg.sender, payValue);
    }

    // 结束拍卖
    function endAuction(uint256 _auctionId) public {
        AuctionInfo storage auction = auctions[_auctionId];
        require(msg.sender == admin, "Only admin");
        require(!auction.ended && auction.startTime + auction.duration <= block.timestamp, "Auction has not ended yet");

        auction.ended = true;

        // 转移 NFT 给获胜者
        if (auction.highestBidder != address(0)) {
            IERC721(auction.nftContract).transferFrom(admin, auction.highestBidder, auction.tokenId);
            
            // 转移资金给卖家
            if (auction.tokenAddress == address(0)) {
                payable(auction.seller).transfer(auction.highestBid);
            } else {
                IERC20(auction.tokenAddress).transfer(auction.seller, auction.highestBid);
            }
        } 
        // else {
        //     // 无人出价，退回 NFT
        //     IERC721(auction.nftContract).transferFrom(admin, auction.seller, auction.tokenId);
        // }

        emit AuctionEnded(_auctionId, auction.highestBidder, auction.highestBid);
    }

    // UUPS 升级授权
    function _authorizeUpgrade(address newImplementation) internal override view {
        // 只有管理员可以升级合约
        require(msg.sender == admin, "Only admin can upgrade");
    }
}