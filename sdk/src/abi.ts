import { parseAbi } from "viem";

export const faestAccountAbi = parseAbi([
  "struct Call { address target; uint256 value; bytes data; }",
  "function execute(address target, uint256 value, bytes data)",
  "function executeBatch(Call[] calls)",
  "function publicKey() view returns (bytes32)",
]);

export const faestAccountFactoryAbi = parseAbi([
  "function createAccount(bytes32 publicKey) payable returns (address)",
  "function addressOf(bytes32 publicKey) view returns (address)",
  "function accountStake() view returns (uint256)",
  "function unstakeDelaySec() view returns (uint32)",
]);

export const stakingRegistryAbi = parseAbi([
  "function getDepositInfo(address account) view returns (uint256 stake, uint32 unstakeDelaySec, uint64 withdrawTime)",
]);
