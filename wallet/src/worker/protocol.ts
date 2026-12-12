export type SignerRequest =
  | { id: number; type: "derive"; prfOutput: ArrayBuffer }
  | { id: number; type: "sign"; sigHash: Uint8Array }
  | { id: number; type: "forget" };

export type SignerResponse =
  | { id: number; type: "derived"; publicKey: Uint8Array }
  | { id: number; type: "signed"; signature: Uint8Array }
  | { id: number; type: "forgotten" }
  | { id: number; type: "error"; code: string; message: string };
