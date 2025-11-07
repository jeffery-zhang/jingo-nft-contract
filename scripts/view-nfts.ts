import { network } from "hardhat";

const { viem } = await network.connect({
  network: "localhost",
});

const publicClient = await viem.getPublicClient();

// 根据地址获取合约
const contract = await viem.getContractAt(
  "JingoNFT",
  "0x5FbDB2315678afecb367f032d93F642f64180aa3",
  {
    client: {
      public: publicClient,
    },
  }
);

const owner = await contract.read.viewOwner();
console.log("Owner:", owner);

const totalSupply = await contract.read.totalSupply();
console.log("Total supply:", totalSupply);

const allNFTs = await contract.read.viewAllMintedNFTs();
console.log("All NFTs:", allNFTs);

const allTransfers = await contract.read.viewAllTransferedNFTs();
console.log("All transfers:", allTransfers);
