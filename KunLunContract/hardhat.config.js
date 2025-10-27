require("@nomicfoundation/hardhat-toolbox");

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.28",
  setting:{

  },
  networks:{
    sepolia: {
      url: `https://sepolia.infura.io/v3/${process.env.TEST_SEPOLIA_INFURA_API_KEY}`,
      accounts: [process.env.PK]
    }
  }
};
