#pragma once

// Black Ops II multiplayer: L3 + R3 in the lobby opens a list of the menus in the game's folder: its .gsc files,
// and folders that hold a menu. The one picked is used from the next match on, until the game is closed.

void pickerStart();
void pickerStop();

// The path of the picked menu's copy of the script name, if it has one.
bool pickerScript(const char* name, char* path, size_t cap, SceKernelStat* st);
