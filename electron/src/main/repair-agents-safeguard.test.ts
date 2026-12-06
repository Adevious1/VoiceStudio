import { describe, expect, it } from 'vitest';
import { localAgentsAllowed } from './repair-agents';

describe('fork safeguard: local coding agents', () => {
  it('is off by default and for falsy values', () => {
    expect(localAgentsAllowed({})).toBe(false);
    for (const value of ['', '0', 'false', 'no', 'off']) {
      expect(localAgentsAllowed({ VOICESTUDIO_ALLOW_LOCAL_AGENTS: value })).toBe(false);
    }
  });

  it('turns on only with an explicit opt-in', () => {
    for (const value of ['1', 'true', 'YES', ' on ']) {
      expect(localAgentsAllowed({ VOICESTUDIO_ALLOW_LOCAL_AGENTS: value })).toBe(true);
    }
  });
});
