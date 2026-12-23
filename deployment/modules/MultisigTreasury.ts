import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";
import Forteetwo42Module from "./Forteetwo42.js";

// The three accounts that control the treasury. They can never be changed
const SIGNERS = [
  "PASTE_SIGNER_1_ADDRESS",
  "PASTE_SIGNER_2_ADDRESS",
  "PASTE_SIGNER_3_ADDRESS",
];

// Approvals needed to send tokens
const REQUIRED_APPROVALS = 2;

// Describes what to deploy: a treasury that holds the Forteetwo42 token
export default buildModule("MultisigTreasuryModule", (m) => {
  // Reuses the token if this deployment already has one
  const { token } = m.useModule(Forteetwo42Module);
  const treasury = m.contract("MultisigTreasury", [
    token,
    SIGNERS,
    REQUIRED_APPROVALS,
  ]);

  return { token, treasury };
});
