const { ethers, upgrades } = require("hardhat");
const { expect } = require("chai");

describe("Test NFT Auction", async function () {
    let nftToken;
    let auction;
    let factory;
    let owner, seller, bidder1, bidder2;
    let nftTokenAddress, auctionAddress, factoryAddress;

    before(async function () {
        [owner, seller, bidder1, bidder2] = await ethers.getSigners();

        // 部署 NFT 合约
        const NftToken = await ethers.getContractFactory("NftToken");
        nftToken = await NftToken.deploy();
        await nftToken.waitForDeployment();
        nftTokenAddress = await nftToken.getAddress();
        console.log("NftToken 合约地址: ", nftTokenAddress);

        // 铸造测试 NFT
        await nftToken.mintTo(seller.address);

        // 部署拍卖代理合约
        // 实际执行的操作：自动部署逻辑合约（在后台完成，不直接返回） > 部署代理合约（返回的 auction 对象是代理合约实例）> 初始化合约（调用 initialize()）
        const Auction = await ethers.getContractFactory("Auction");
        auction = await upgrades.deployProxy(Auction, [], { kind: 'uups' });
        await auction.waitForDeployment();
        auctionAddress = await auction.getAddress();
        console.log("Auction 代理合约地址: ", auctionAddress);

        // 部署工厂合约
        const AuctionFactory = await ethers.getContractFactory("AuctionFactory");
        factory = await AuctionFactory.deploy(auctionAddress);
        await factory.waitForDeployment();
        factoryAddress = await factory.getAddress();
        console.log("Auction 工厂合约地址: ", factoryAddress);
    });

    it("Should create auction", async function () {
        const tokenId = 0;
        // 卖家给代理合约授权
        await nftToken.connect(seller).setApprovalForAll(auctionAddress, true);
        // 创建拍卖
        await auction.createAuction(10, ethers.parseEther("0.01"), nftTokenAddress, tokenId);

        const auctionInfo = await auction.auctions(0);
        console.log("创建拍卖成功: ", auctionInfo);
        expect(auctionInfo.nftContract).to.equal(nftTokenAddress);
    });

    // it("Should place bid", async function () {
    //     设置ETH > USD 预言机映射
    //     await auction.setPriceFeed(ethers.ZeroAddress, "0x694AA1769357215DE4FAC081bf1f309aDC325306");
    //     await auction.connect(bidder1).placeBid(0, ethers.parseEther("0.1"), ethers.ZeroAddress, { value: ethers.parseEther("0.1") });
    // });

    it("Should end auction", async function () {
        // 时间快进
        await ethers.provider.send("evm_increaseTime", [10]);
        await ethers.provider.send("evm_mine");

        await auction.endAuction(0);
    });

    it("Should create new auction via factory", async function () {
        const tx = await factory.connect(owner).createAuction();
        const receipt = await tx.wait();
        const newAuctionAddress = receipt.logs[0].address;
        console.log("新创建的拍卖合约地址: ", newAuctionAddress);

        expect(newAuctionAddress).to.not.equal(auctionAddress);
    });

});