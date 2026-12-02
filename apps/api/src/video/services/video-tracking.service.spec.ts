import { toFrames } from './video-tracking.service';

describe('toFrames', () => {
  it('groups tracks by timestamp and normalises feet position to 0-1', () => {
    const frames = toFrames(
      [
        { timestamp_ms: 1000, track_id: 2, box: [300, 100, 340, 200] },
        { timestamp_ms: 0, track_id: 1, box: [50, 100, 90, 300] },
        { timestamp_ms: 0, track_id: 2, box: [600, 80, 640, 360] },
      ],
      640,
      360,
    );

    expect(frames.map((f) => f.timestamp)).toEqual([0, 1000]);
    expect(frames[0].players).toEqual([
      { playerId: 'track-1', x: 70 / 640, y: 300 / 360, rotation: 0 },
      { playerId: 'track-2', x: 620 / 640, y: 1, rotation: 0 },
    ]);
    expect(frames[1].players).toEqual([
      { playerId: 'track-2', x: 320 / 640, y: 200 / 360, rotation: 0 },
    ]);
  });

  it('returns an empty list when the worker found no tracks', () => {
    expect(toFrames([], 640, 360)).toEqual([]);
  });
});
