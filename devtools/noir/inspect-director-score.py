#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later

"""Read frame labels and score script IDs from an uncompressed Director 5 movie."""

import argparse
from pathlib import Path
import struct


def read_resources(archive):
    little_endian = archive[:4] == b"XFIR"
    if not little_endian and archive[:4] != b"RIFX":
        raise ValueError("expected a RIFX archive")
    endian = "<" if little_endian else ">"

    def tag(offset):
        raw = archive[offset:offset + 4]
        return raw[::-1] if little_endian else raw

    if tag(8) != b"MV93" or tag(12) != b"imap":
        raise ValueError("expected an uncompressed Director movie with an imap")
    map_offset, version = struct.unpack_from(endian + "II", archive, 24)
    if version != 0x4C1 or tag(map_offset) != b"mmap":
        raise ValueError("expected a Director 5 memory map")
    header_size, entry_size, _, used = struct.unpack_from(endian + "HHII", archive, map_offset + 8)
    first_entry = map_offset + 8 + header_size
    if header_size < 24 or entry_size < 20 or first_entry + entry_size * used > len(archive):
        raise ValueError("invalid resource map size")

    resources = {}
    for offset in range(first_entry, first_entry + entry_size * used, entry_size):
        kind = tag(offset)
        if kind in (b"VWLB", b"VWSC"):
            size, start = struct.unpack_from(endian + "II", archive, offset + 4)
            if tag(start) != kind or start + 8 + size > len(archive):
                raise ValueError(f"invalid {kind.decode()} resource")
            resources.setdefault(kind, archive[start + 8:start + 8 + size])
    if b"VWSC" not in resources:
        raise ValueError("movie has no score")
    return resources


def read_labels(raw):
    if raw is None:
        return []
    count, = struct.unpack_from(">H", raw)
    table_end = 2 + (count + 1) * 4
    records = list(struct.iter_unpack(">HH", raw[2:table_end]))
    if len(records) != count + 1:
        raise ValueError("truncated frame label table")
    labels = []
    for (frame, begin), (_, end) in zip(records, records[1:]):
        if not begin <= end <= len(raw) - table_end:
            raise ValueError("invalid frame label offset")
        name = raw[table_end + begin:table_end + end].split(b"\r", 1)[0].decode("cp1252", "replace")
        labels.append((frame, name))
    return labels


def read_actions(score):
    # Director 5 score updates are big-endian even in an XFIR archive.
    # The first four bytes of the score channel hold the cast and member IDs.
    pos = 20
    if len(score) < pos:
        raise ValueError("truncated score header")
    current = bytearray(4)
    actions = [(0, 0)]  # Frame numbering starts at one.
    while pos < len(score):
        frame_size, = struct.unpack_from(">H", score, pos)
        if frame_size == 0:
            break
        end = pos + frame_size
        pos += 2
        if end < pos or end > len(score):
            raise ValueError("invalid score frame size")
        while pos < end:
            length, channel_offset = struct.unpack_from(">HH", score, pos)
            pos += 4
            if pos + length > end:
                raise ValueError("channel update extends past its frame")
            copied = min(length, len(current) - channel_offset)
            if copied > 0:
                current[channel_offset:channel_offset + copied] = score[pos:pos + copied]
            pos += length
        actions.append(struct.unpack(">HH", current))
    return actions


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("movie", type=Path)
    parser.add_argument("--frame", type=int, help="show the script for a specific frame")
    args = parser.parse_args()
    try:
        resources = read_resources(args.movie.read_bytes())
        actions = read_actions(resources[b"VWSC"])
        labels = read_labels(resources.get(b"VWLB"))
        if args.frame is not None:
            if not 1 <= args.frame < len(actions):
                raise ValueError(f"frame must be between 1 and {len(actions) - 1}")
            label = next((name for frame, name in reversed(labels) if frame <= args.frame), "")
            frames = [(args.frame, label)]
        else:
            frames = labels
        for frame, name in frames:
            if not 1 <= frame < len(actions):
                continue
            cast, member = actions[frame]
            print(f"{frame:5d}  {name:16s}  cast {cast} / script {member}")
    except (OSError, ValueError, struct.error) as error:
        parser.exit(1, f"{args.movie}: {error}\n")


if __name__ == "__main__":
    main()
