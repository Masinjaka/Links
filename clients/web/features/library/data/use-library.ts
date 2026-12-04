import { useCallback, useEffect, useRef, useState } from 'react';
import { currentUser, signOut, type User } from '../../../app/cloud';
import { bindOwner, readLibrary } from './database';
import { syncLibrary } from './sync';
import { errorMessage, type Library } from '../domain/models';

export function useLibrary() {
  const [library, setLibrary] = useState<Library>({
    links: [],
    collections: [],
    preferences: {},
    offlineUrls: [],
  });
  const [user, setUser] = useState<User | null>(null);
  const [ready, setReady] = useState(false);
  const [busy, setBusy] = useState(false);
  const [syncing, setSyncing] = useState(false);
  const [notice, setNotice] = useState('');
  const authenticated = useRef(false);
  const runningSync = useRef(false);

  const load = useCallback(async () => setLibrary(await readLibrary()), []);
  const sync = useCallback(async () => {
    if (!user || runningSync.current) return;
    runningSync.current = true;
    setSyncing(true);
    try {
      await syncLibrary(user.$id);
      await load();
    } catch (error) {
      setNotice(errorMessage(error));
    } finally {
      runningSync.current = false;
      setSyncing(false);
    }
  }, [user, load]);
  const restore = useCallback(async () => {
    const account = await currentUser();
    if (account) {
      try {
        await bindOwner(account.$id);
      } catch (error) {
        await signOut();
        throw error;
      }
    }
    setUser(account);
    authenticated.current = true;
  }, []);
  useEffect(() => {
    let live = true;
    load()
      .then(() => {
        if (live) setReady(true);
      })
      .catch((error) => setNotice(errorMessage(error)));
    restore().catch((error) => setNotice(errorMessage(error)));
    const changed = () => {
      void load().catch((error) => setNotice(errorMessage(error)));
    };
    window.addEventListener('rohy:changed', changed);
    return () => {
      live = false;
      window.removeEventListener('rohy:changed', changed);
    };
  }, [load, restore]);
  useEffect(() => {
    if (user) void sync();
    let debounce: ReturnType<typeof setTimeout>;
    const changed = () => {
      clearTimeout(debounce);
      debounce = setTimeout(sync, 1500);
    };
    const resume = () => {
      if (!authenticated.current) void restore().catch((error) => setNotice(errorMessage(error)));
      else void sync();
    };
    const timer = setInterval(resume, 60_000);
    window.addEventListener('rohy:changed', changed);
    window.addEventListener('online', resume);
    window.addEventListener('focus', resume);
    return () => {
      clearTimeout(debounce);
      clearInterval(timer);
      window.removeEventListener('rohy:changed', changed);
      window.removeEventListener('online', resume);
      window.removeEventListener('focus', resume);
    };
  }, [sync, user, restore]);
  const run = async (action: () => Promise<unknown>) => {
    setBusy(true);
    setNotice('');
    try {
      await action();
      await load();
      return true;
    } catch (error) {
      setNotice(errorMessage(error));
      return false;
    } finally {
      setBusy(false);
    }
  };
  const logout = () =>
    run(async () => {
      await signOut();
      setUser(null);
    });
  return { library, user, ready, busy, syncing, notice, setNotice, run, sync, restore, logout };
}
export type LibraryState = ReturnType<typeof useLibrary>;
