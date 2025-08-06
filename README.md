# 功能说明
NFT 合约:
    基于 ERC721 标准
    支持单个和批量铸造
    支持 NFT 转移

拍卖合约:
    支持 ETH 和 ERC20 出价
    使用 Chainlink 预言机进行价格转换
    支持 UUPS 升级模式
    完整的拍卖生命周期管理

工厂合约:
    使用克隆模式高效创建拍卖实例
    集中管理所有拍卖合约

# 部署步骤
安装依赖:
npm install dotenv
npm install @openzeppelin/contracts
npm install @openzeppelin/contracts-upgradeable
npm install -d @openzeppelin/hardhat-upgrades
npm install --global mocha
npm install -D hardhat-deploy
npm install @chainlink/contracts

配置环境变量 (.env):
INFURA_API_KEY=your_infura_key
PRIVATE_KEY=your_private_key
ETHERSCAN_API_KEY=your_etherscan_key

编译合约:
npx hardhat compile

部署到测试网：
npx hardhat deploy --network sepolia