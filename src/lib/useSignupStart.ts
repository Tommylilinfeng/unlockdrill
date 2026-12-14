import { useRef } from 'react';
import { recordAmplitude } from './amplitude';

// One start per screen, even if validation fails and the visitor edits again.
export function useSignupStart() {
  const started = useRef(false);
  return () => {
    if (started.current) return;
    started.current = true;
    recordAmplitude('signup_started');
  };
}
