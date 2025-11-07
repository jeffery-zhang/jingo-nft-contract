import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("JingoModule", (m) => {
  const deployer = m.getAccount(0);
  if (!deployer) {
    throw new Error("No deployer found");
  }

  const jingo = m.contract("JingoNFT", [deployer]);

  return { jingo };
});
