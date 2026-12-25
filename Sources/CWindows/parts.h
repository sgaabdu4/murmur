#pragma once
#include "common.h"
#include <utility>
#include <algorithm>
#include <vector>

std::vector<std::pair<std::wstring, std::wstring>> microphones();
HWND mainWindow();
HICON waveIcon(int size, COLORREF colour);
bool settingsMessage(MSG *message);
