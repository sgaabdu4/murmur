#pragma once
#include "common.h"
#include <objidl.h>
#include <algorithm>
#include <vector>
namespace Gdiplus {
using std::max;
using std::min;
}
#include <gdiplus.h>
#pragma comment(lib, "gdiplus.lib")

void startDrawing();
void addCapsule(Gdiplus::GraphicsPath &path, float x, float y, float width, float height);
