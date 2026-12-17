/* ScummVM - Graphic Adventure Engine
 *
 * ScummVM is the legal property of its developers, whose names
 * are too numerous to list here. Please refer to the COPYRIGHT
 * file distributed with this source distribution.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#include "base/plugins.h"

#include "engines/advancedDetector.h"

#include "common/config-manager.h"
#include "common/file.h"
#include "common/macresman.h"
#include "common/formats/winexe.h"

#include "noir/director.h"

namespace {

const PlainGameDescriptor games[] = {
    {"noir", "Noir: A Shadowy Thriller"},
    {nullptr, nullptr}
};

const Noir::DirectorGameDescription descriptions[] = {
    {{"noir", "", AD_ENTRY2s("NOIR.EXE", "t:67b701f6f646483bb2a024ac1044c2a4", 933871,
                            "CS630.DIR", "f:3238aafd1ce2329340170bbbab2e074c", 10458892),
      Common::IT_ITA, Common::kPlatformWindows, ADGF_UNSTABLE, GUIO1(GUIO_NOASPECT)},
     Noir::GID_GENERIC, 500},
    {AD_TABLE_END_MARKER, Noir::GID_GENERIC, 0}
};

static const DebugChannelDef debugFlagList[] = {
	{Noir::kDebug32bpp, "32bpp", "Work in 32bpp mode"},
	{Noir::kDebugCompile, "compile", "Lingo Compilation"},
	{Noir::kDebugCompileOnly, "compileonly", "Skip Lingo code execution"},
	{Noir::kDebugConsole, "console", "Open the debug console"},
	{Noir::kDebugDesktop, "desktop", "Show the Classic Mac desktop"},
	{Noir::kDebugEndVideo, "endvideo", "Fake that the end of video is reached setting"},
	{Noir::kDebugEvents, "events", "Event processing"},
	{Noir::kDebugFast, "fast", "Fast (no delay) playback"},
	{Noir::kDebugFewFramesOnly, "fewframesonly", "Only run the first 10 frames"},
	{Noir::kDebugImages, "images", "Image drawing"},
	{Noir::kDebugLingoExec, "lingoexec", "Lingo Execution"},
	{Noir::kDebugLingoStrict, "lingostrict", "Drop into debugger on Lingo error"},
	{Noir::kDebugLoading, "loading", "Loading"},
	{Noir::kDebugNoBytecode, "nobytecode", "Do not execute Lscr bytecode"},
	{Noir::kDebugNoLoop, "noloop", "Do not loop the playback"},
	{Noir::kDebugParse, "parse", "Lingo code parsing"},
	{Noir::kDebugPreprocess, "preprocess", "Lingo preprocessing"},
	{Noir::kDebugScreenshot, "screenshot", "screenshot each frame"},
	{Noir::kDebugSlow, "slow", "Slow playback"},
	{Noir::kDebugSound, "sound", "Sound playback"},
	{Noir::kDebugText, "text", "Text rendering"},
	{Noir::kDebugXObj, "xobj", "XObjects"},
	{Noir::kDebugLingoThe, "lingothe", "Lingo \"the\" entities"},
	{Noir::kDebugPaused, "paused", "Pause first movie right after start"},
	{Noir::kDebugPauseOnLoad, "pauseonload", "Pause every movie right after loading"},
	{Noir::kDebugSaving, "saving", "Show Debug output while saving movies"},
	{Noir::kDebugPaths, "paths", "Show path resolving"},
	DEBUG_CHANNEL_END
};

class NoirMetaEngineDetection : public AdvancedMetaEngineDetection<Noir::DirectorGameDescription> {
public:
    NoirMetaEngineDetection() : AdvancedMetaEngineDetection(descriptions, games) {
        _flags = kADFlagMatchFullPaths;
    }

    const char *getName() const override { return "noir"; }
    const char *getEngineName() const override { return "Noir: A Shadowy Thriller"; }
    const char *getOriginalCopyright() const override { return "Noir: A Shadowy Thriller (C) 1996 Cyberdreams"; }
    const DebugChannelDef *getDebugChannels() const override { return debugFlagList; }
};

} // namespace

REGISTER_PLUGIN_STATIC(NOIR_DETECTION, PLUGIN_TYPE_ENGINE_DETECTION, NoirMetaEngineDetection);
