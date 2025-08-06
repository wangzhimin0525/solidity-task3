const { ethers, upgrades } = require("hardhat");

// async function main() {
//     // 部署 NFT 合约
//     const NftToken = await ethers.getContractFactory("NftToken");
//     const nftToken = await NftToken.deploy();
//     await nftToken.waitForDeployment();
//     const nftTokenAddress = await nftToken.getAddress();
//     console.log("NftToken 合约地址: ", nftTokenAddress);

//     // 部署拍卖逻辑合约
//     const Auction = await ethers.getContractFactory("Auction");
//     const auctionImpl = await upgrades.deployImplementation(Auction);
//     console.log("Auction 逻辑合约地址: ", auctionImpl);

//     // 部署工厂合约
//     const AuctionFactory = await ethers.getContractFactory("AuctionFactory");
//     const factory = await AuctionFactory.deploy(auctionImpl);
//     await factory.waitForDeployment();
//     const factoryAddress = await factory.getAddress();
//     console.log("Auction 工厂合约地址: ", factoryAddress);

//     // 创建代理合约
//     const proxy = await upgrades.deployProxy(Auction, [], {kind: 'uups'});
//     await proxy.waitForDeployment();
//     const proxyAddress = await proxy.getAddress();
//     console.log("Auction 代理合约地址: ", proxyAddress);
// }

// main()
//   .then(() => process.exit(0))
//   .catch((error) => {
//     console.error(error);
//     process.exit(1);
//   });
// 部署方式：npx hardhat run deploy/deploy.js

module.exports = async ({ getNamedAccounts }) => {
    const { deployer } = await getNamedAccounts();
    console.log("部署用户地址: ", deployer);
    // 部署 NFT 合约
    const NftToken = await ethers.getContractFactory("NftToken");
    const nftToken = await NftToken.deploy();
    await nftToken.waitForDeployment();
    const nftTokenAddress = await nftToken.getAddress();
    console.log("NftToken 合约地址: ", nftTokenAddress);

    // 部署拍卖逻辑合约
    const Auction = await ethers.getContractFactory("Auction");
    const auctionImpl = await upgrades.deployImplementation(Auction);
    console.log("Auction 逻辑合约地址: ", auctionImpl);

    // 部署工厂合约
    const AuctionFactory = await ethers.getContractFactory("AuctionFactory");
    const factory = await AuctionFactory.deploy(auctionImpl);
    await factory.waitForDeployment();
    const factoryAddress = await factory.getAddress();
    console.log("Auction 工厂合约地址: ", factoryAddress);

    // 创建代理合约
    const proxy = await upgrades.deployProxy(Auction, [], {kind: 'uups'});
    await proxy.waitForDeployment();
    const proxyAddress = await proxy.getAddress();
    console.log("Auction 代理合约地址: ", proxyAddress);
}

module.exports.tags = ["mydeploy"];