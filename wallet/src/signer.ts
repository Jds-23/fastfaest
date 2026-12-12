import { bytesToHex, type Hex } from "viem";
import { WalletError } from "./errors";
import type { SignerRequest, SignerResponse } from "./worker/protocol";

type Pending = (response: SignerResponse) => void;
type WithoutId<Request> = Request extends unknown ? Omit<Request, "id"> : never;
type RequestBody = WithoutId<SignerRequest>;

const worker = new Worker(new URL("./worker/signer.ts", import.meta.url), { type: "module" });
const pending = new Map<number, Pending>();
let nextRequestId = 0;

worker.addEventListener("message", (event: MessageEvent<SignerResponse>) => {
  const resolve = pending.get(event.data.id);
  if (resolve === undefined) throw new Error(`signer response without request ${event.data.id}`);
  pending.delete(event.data.id);
  resolve(event.data);
});

function request(body: RequestBody, transfer: Transferable[]): Promise<SignerResponse> {
  const id = nextRequestId++;
  return new Promise((resolve) => {
    pending.set(id, resolve);
    worker.postMessage({ ...body, id }, transfer);
  });
}

function assertResponse<Type extends SignerResponse["type"]>(response: SignerResponse, type: Type): Extract<SignerResponse, { type: Type }> {
  if (response.type === "error") throw new WalletError(response.code, response.message);
  if (response.type !== type) throw new Error(`signer answered ${response.type}, expected ${type}`);
  return response as Extract<SignerResponse, { type: Type }>;
}

export async function deriveKey(prfOutput: ArrayBuffer): Promise<Hex> {
  const response = await request({ type: "derive", prfOutput }, [prfOutput]);
  if (prfOutput.byteLength !== 0) throw new Error("PRF output was not transferred to the signer");
  return bytesToHex(assertResponse(response, "derived").publicKey);
}

export async function signHash(sigHash: Uint8Array): Promise<Uint8Array> {
  return assertResponse(await request({ type: "sign", sigHash }, []), "signed").signature;
}

export async function forgetKey(): Promise<void> {
  assertResponse(await request({ type: "forget" }, []), "forgotten");
}
