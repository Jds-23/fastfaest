import { useCallback, useState } from "react";
import { errorMessage } from "./errors";

export interface Action<Argument extends unknown[]> {
  run: (...argument: Argument) => Promise<void>;
  busy: boolean;
  error: string | null;
}

export function useAction<Argument extends unknown[]>(task: (...argument: Argument) => Promise<void>): Action<Argument> {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const run = useCallback(
    async (...argument: Argument) => {
      setBusy(true);
      setError(null);
      try {
        await task(...argument);
      } catch (caught) {
        setError(errorMessage(caught));
      } finally {
        setBusy(false);
      }
    },
    [task],
  );
  return { run, busy, error };
}
