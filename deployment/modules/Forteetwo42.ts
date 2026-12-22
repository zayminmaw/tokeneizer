import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

// Describes what to deploy: one Forteetwo42 token contract
export default buildModule("Forteetwo42Module", (m) => {
  const token = m.contract("Forteetwo42");

  return { token };
});
