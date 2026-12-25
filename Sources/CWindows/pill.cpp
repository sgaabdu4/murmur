#include "drawing.h"
#include "parts.h"
#include <windowsx.h>
#include <cmath>

using namespace Gdiplus;

namespace {
const float width = 480, height = 80, pillHeight = 44, below = 12;
const float shape[14] = {0.35f, 0.5f, 0.65f, 0.55f, 0.8f, 0.95f, 1, 1, 0.95f, 0.8f, 0.55f, 0.65f, 0.5f, 0.35f};
const float waveWidth = 14 * 3 + 13 * 3;

struct Pill {
    HWND window = nullptr;
    void (*clicked)(MwPillButton) = nullptr;
    MwPillState state = MW_PILL_HIDDEN, drawn = MW_PILL_LISTENING;
    std::wstring text;
    float levels[14] = {}, bars[14] = {};
    float shown = 0, hover = 0, scale = 1, tick = 0;
    bool pointedAt = false, pointsAtButton = false, moving = false;
    ULONGLONG last = 0;
    RectF button;
} pill;

bool isWave(MwPillState state) { return state == MW_PILL_LISTENING || state == MW_PILL_FINISHING || state == MW_PILL_WORKING; }

bool isWriting(MwPillState state) { return state == MW_PILL_FINISHING || state == MW_PILL_WORKING; }

float toward(float now, float goal, float step) { return now < goal ? std::min(goal, now + step) : std::max(goal, now - step); }

float barGoal(int i) {
    float fromMiddle = std::fabs(i - 6.5f);
    return 4 + 20 * shape[i] * pill.levels[std::max(0, 13 - (int)(fromMiddle * 1.2f))];
}

float textWidth(Graphics &g, const Font &font, const std::wstring &text) {
    RectF box;
    g.MeasureString(text.c_str(), (INT)text.size(), &font, PointF(0, 0), StringFormat::GenericTypographic(), &box);
    return box.Width;
}

void drawSliders(Graphics &g, float x, float y, BYTE strength) {
    Pen line(Color(strength, 255, 255, 255), 1.4f);
    SolidBrush knob(Color(strength, 255, 255, 255));
    const float knobs[3] = {4, 9, 5.5f};
    for (int i = 0; i < 3; i++) {
        float at = y + i * 4.5f;
        g.DrawLine(&line, x, at, x + 13, at);
        g.FillEllipse(&knob, x + knobs[i] - 1.8f, at - 1.8f, 3.6f, 3.6f);
    }
}

void drawDots(Graphics &g, float centre, float middle) {
    float turn = GetTickCount64() % 1200 / 1200.0f;
    for (int i = 0; i < 3; i++) {
        float bright = 0.3f + 0.7f * std::max(0.0f, std::sin((turn - i / 6.0f) * 6.2831853f));
        SolidBrush dot(Color((BYTE)(255 * bright), 255, 255, 255));
        g.FillEllipse(&dot, centre - 15 + i * 12, middle - 3, 6.0f, 6.0f);
    }
}

void drawTick(Graphics &g, float centre, float middle, float drawn) {
    if (drawn <= 0) return;
    const PointF from(centre - 5.5f, middle + 0.5f), turn(centre - 1.7f, middle + 4.3f), to(centre + 5.5f, middle - 3.7f);
    const float corner = 0.33f;
    Pen line(Color(255, 255, 255, 255), 2);
    line.SetStartCap(LineCapRound);
    line.SetEndCap(LineCapRound);
    line.SetLineJoin(LineJoinRound);
    float first = std::min(1.0f, drawn / corner), second = std::max(0.0f, (drawn - corner) / (1 - corner));
    PointF points[3] = {from, PointF(from.X + (turn.X - from.X) * first, from.Y + (turn.Y - from.Y) * first),
                        PointF(turn.X + (to.X - turn.X) * second, turn.Y + (to.Y - turn.Y) * second)};
    g.DrawLines(&line, points, second > 0 ? 3 : 2);
}

float drawKey(Graphics &g, const Font &font, const std::wstring &name, float x, float middle, float keyWidth) {
    GraphicsPath edge;
    const float round = 14, y = middle - 11.5f, w = keyWidth - 1, h = 23;
    x += 0.5f;
    edge.AddArc(x, y, round, round, 180, 90);
    edge.AddArc(x + w - round, y, round, round, 270, 90);
    edge.AddArc(x + w - round, y + h - round, round, round, 0, 90);
    edge.AddArc(x, y + h - round, round, round, 90, 90);
    edge.CloseFigure();
    SolidBrush fill(Color(33, 255, 255, 255)), white(Color(255, 255, 255, 255));
    Pen rim(Color(71, 255, 255, 255), 1);
    g.FillPath(&fill, &edge);
    g.DrawPath(&rim, &edge);
    StringFormat format(StringFormat::GenericTypographic());
    format.SetAlignment(StringAlignmentCenter);
    format.SetLineAlignment(StringAlignmentCenter);
    g.DrawString(name.c_str(), (INT)name.size(), &font, RectF(x, y, w, h), &format, &white);
    return x - 0.5f + keyWidth;
}

void draw() {
    const int w = (int)std::lround(width * pill.scale), h = (int)std::lround(height * pill.scale);
    BITMAPINFO about{};
    about.bmiHeader = {sizeof(BITMAPINFOHEADER), w, -h, 1, 32, BI_RGB};
    void *bits = nullptr;
    HDC screen = GetDC(nullptr), memory = CreateCompatibleDC(screen);
    HBITMAP bitmap = CreateDIBSection(memory, &about, DIB_RGB_COLORS, &bits, nullptr, 0);
    HGDIOBJ old = SelectObject(memory, bitmap);
    {
        Bitmap canvas(w, h, w * 4, PixelFormat32bppPARGB, static_cast<BYTE *>(bits));
        Graphics g(&canvas);
        g.SetSmoothingMode(SmoothingModeAntiAlias);
        g.SetPixelOffsetMode(PixelOffsetModeHalf);
        g.SetTextRenderingHint(TextRenderingHintAntiAliasGridFit);
        float grow = 0.85f + 0.15f * pill.shown;
        g.TranslateTransform(width / 2 * pill.scale, (height - below) * pill.scale);
        g.ScaleTransform(grow * pill.scale, grow * pill.scale);
        g.TranslateTransform(-width / 2, -(height - below));

        Font font(L"Segoe UI", 13, FontStyleRegular, UnitPixel);
        const bool wave = isWave(pill.drawn), learned = pill.drawn == MW_PILL_LEARNED, done = pill.drawn == MW_PILL_DONE, keys = pill.drawn == MW_PILL_NOT_PASTED;
        std::wstring undo = L"Undo";
        float words = wave ? 0 : std::min(textWidth(g, font, pill.text), 380.0f);
        float inside = wave ? waveWidth : words + (learned ? 14 + textWidth(g, font, undo) : 0);
        const std::wstring control = L"Ctrl";
        const float controlWidth = keys ? textWidth(g, font, control) + 14 : 0;
        float full = 48 + inside + (wave ? 37 * pill.hover : 0);
        if (done) full = 48 + waveWidth - (4 + waveWidth) * std::min(1.0f, pill.tick * 2.5f);
        if (keys) full = 20 + words + 10 + controlWidth + 4 + 24 + 12;
        float x = (width - full) / 2, y = height - below - pillHeight, middle = y + pillHeight / 2;
        GraphicsPath edge;
        addCapsule(edge, x + 0.5f, y + 0.5f, full - 1, pillHeight - 1);
        SolidBrush black(Color(255, 0, 0, 0));
        Pen rim(Color(61, 255, 255, 255), 1);
        g.FillPath(&black, &edge);
        g.DrawPath(&rim, &edge);

        x += keys ? 20 : 24;
        if (done) {
            pill.button = RectF();
            drawTick(g, width / 2, middle, (pill.tick - 0.35f) / 0.65f);
        } else if (wave) {
            SolidBrush white(Color(255, 255, 255, 255));
            if (isWriting(pill.drawn)) drawDots(g, x + waveWidth / 2, middle);
            else for (int i = 0; i < 14; i++) {
                GraphicsPath bar;
                addCapsule(bar, x + i * 6, middle - pill.bars[i] / 2, 3, pill.bars[i]);
                g.FillPath(&white, &bar);
            }
            BYTE seen = (BYTE)(255 * pill.hover);
            float right = x + waveWidth + 16;
            if (seen > 40) {
                Pen divider(Color((BYTE)(seen / 5), 255, 255, 255), 1);
                g.DrawLine(&divider, right, middle - 9, right, middle + 9);
                pill.button = RectF(right + 9, middle - 14, 28, 28);
                if (pill.pointsAtButton) {
                    SolidBrush glow(Color(43, 255, 255, 255));
                    g.FillEllipse(&glow, pill.button);
                }
                drawSliders(g, pill.button.X + 7.5f, middle - 4.5f, (BYTE)(seen * (pill.pointsAtButton ? 1.0f : 0.7f)));
            } else {
                pill.button = RectF();
            }
        } else {
            StringFormat format(StringFormat::GenericTypographic());
            format.SetLineAlignment(StringAlignmentCenter);
            format.SetTrimming(StringTrimmingEllipsisCharacter);
            format.SetFormatFlags(format.GetFormatFlags() | StringFormatFlagsNoWrap);
            SolidBrush white(Color(255, 255, 255, 255)), soft(Color(pill.pointsAtButton ? 255 : 153, 255, 255, 255));
            g.DrawString(pill.text.c_str(), (INT)pill.text.size(), &font, RectF(x, y, words + 2, pillHeight), &format, &white);
            if (learned) {
                float at = x + words + 14, size = textWidth(g, font, undo);
                g.DrawString(undo.c_str(), (INT)undo.size(), &font, RectF(at, y, size + 2, pillHeight), &format, &soft);
                pill.button = RectF(at - 8, y, size + 16, pillHeight);
            } else {
                pill.button = RectF();
            }
            if (keys) drawKey(g, font, L"V", drawKey(g, font, control, x + words + 10, middle, controlWidth) + 4, middle, 24);
        }
    }
    POINT from{0, 0};
    SIZE size{w, h};
    BLENDFUNCTION blend{AC_SRC_OVER, 0, (BYTE)(255 * pill.shown), AC_SRC_ALPHA};
    UpdateLayeredWindow(pill.window, screen, nullptr, &size, memory, &from, 0, &blend, ULW_ALPHA);
    SelectObject(memory, old);
    DeleteObject(bitmap);
    DeleteDC(memory);
    ReleaseDC(nullptr, screen);
}

void step() {
    ULONGLONG now = GetTickCount64();
    float seconds = std::min(0.05f, (now - pill.last) / 1000.0f);
    pill.last = now;
    bool still = true;
    auto move = [&](float &value, float goal, float speed) {
        value = toward(value, goal, seconds * speed);
        if (value != goal) still = false;
    };
    move(pill.shown, pill.state == MW_PILL_HIDDEN ? 0.0f : 1.0f, 1 / 0.2f);
    move(pill.hover, pill.pointedAt && isWave(pill.drawn) ? 1.0f : 0.0f, 1 / 0.26f);
    move(pill.tick, pill.drawn == MW_PILL_DONE ? 1.0f : 0.0f, pill.drawn == MW_PILL_DONE ? 1 / 0.4f : 1000);
    for (int i = 0; i < 14; i++) move(pill.bars[i], barGoal(i), 160);
    if (isWriting(pill.state)) still = false;
    draw();
    if (still) {
        KillTimer(pill.window, 1);
        pill.moving = false;
        if (pill.state == MW_PILL_HIDDEN) ShowWindow(pill.window, SW_HIDE);
    }
}

void wakeUp() {
    if (pill.moving) return;
    pill.moving = true;
    pill.last = GetTickCount64();
    SetTimer(pill.window, 1, 15, nullptr);
}

void place() {
    POINT mouse;
    GetCursorPos(&mouse);
    MONITORINFO screen{sizeof(screen)};
    GetMonitorInfoW(MonitorFromPoint(mouse, MONITOR_DEFAULTTONEAREST), &screen);
    // Moving first lets Windows tell us the right size for that screen.
    SetWindowPos(pill.window, HWND_TOPMOST, screen.rcWork.left, screen.rcWork.top, 0, 0, SWP_NOSIZE | SWP_NOACTIVATE);
    pill.scale = GetDpiForWindow(pill.window) / 96.0f;
    int x = (screen.rcWork.left + screen.rcWork.right - (int)(width * pill.scale)) / 2;
    int y = screen.rcWork.bottom - (int)(height * pill.scale);
    SetWindowPos(pill.window, HWND_TOPMOST, x, y, 0, 0, SWP_NOSIZE | SWP_NOACTIVATE);
}

LRESULT CALLBACK handle(HWND window, UINT message, WPARAM w, LPARAM l) {
    switch (message) {
    case WM_TIMER:
        step();
        return 0;
    case WM_MOUSEACTIVATE: return MA_NOACTIVATE;
    case WM_MOUSEMOVE: {
        TRACKMOUSEEVENT leave{sizeof(leave), TME_LEAVE, window, 0};
        TrackMouseEvent(&leave);
        bool onButton = pill.button.Contains(GET_X_LPARAM(l) / pill.scale, GET_Y_LPARAM(l) / pill.scale);
        if (!pill.pointedAt || onButton != pill.pointsAtButton) {
            pill.pointedAt = true;
            pill.pointsAtButton = onButton;
            wakeUp();
        }
        return 0;
    }
    case WM_MOUSELEAVE:
        pill.pointedAt = pill.pointsAtButton = false;
        wakeUp();
        return 0;
    case WM_LBUTTONUP:
        if (pill.button.Contains(GET_X_LPARAM(l) / pill.scale, GET_Y_LPARAM(l) / pill.scale))
            pill.clicked(pill.drawn == MW_PILL_LEARNED ? MW_PILL_UNDO : MW_PILL_SETTINGS);
        return 0;
    case WM_SETCURSOR:
        SetCursor(LoadCursorW(nullptr, pill.pointsAtButton ? IDC_HAND : IDC_ARROW));
        return TRUE;
    default: return DefWindowProcW(window, message, w, l);
    }
}
}

void startDrawing() {
    static ULONG_PTR token = [] {
        ULONG_PTR made = 0;
        GdiplusStartupInput input;
        GdiplusStartup(&made, &input, nullptr);
        return made;
    }();
    (void)token;
}

void addCapsule(GraphicsPath &path, float x, float y, float width, float height) {
    float round = std::min(width, height);
    path.AddArc(x, y, round, round, 180, 90);
    path.AddArc(x + width - round, y, round, round, 270, 90);
    path.AddArc(x + width - round, y + height - round, round, round, 0, 90);
    path.AddArc(x, y + height - round, round, round, 90, 90);
    path.CloseFigure();
}

void mw_pill_create(void (*clicked)(MwPillButton button)) {
    startDrawing();
    pill.clicked = clicked;
    WNDCLASSW kind{};
    kind.lpfnWndProc = handle;
    kind.hInstance = GetModuleHandleW(nullptr);
    kind.lpszClassName = L"MurmurPill";
    RegisterClassW(&kind);
    const DWORD style = WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE;
    pill.window = CreateWindowExW(style, kind.lpszClassName, L"Murmur", WS_POPUP, 0, 0, 10, 10, nullptr, nullptr, kind.hInstance, nullptr);
}

void mw_pill_set(MwPillState state, const char *text) {
    bool wasHidden = pill.state == MW_PILL_HIDDEN;
    pill.state = state;
    if (state != MW_PILL_HIDDEN) {
        if (!isWave(state) || !isWave(pill.drawn)) pill.pointsAtButton = false;
        pill.drawn = state;
        pill.text = wide(text);
        const wchar_t *title = state == MW_PILL_LISTENING ? L"Listening" : isWave(state) ? L"Writing" : pill.text.c_str();
        SetWindowTextW(pill.window, title);
        if (wasHidden) {
            place();
            if (state == MW_PILL_LISTENING) for (int i = 0; i < 14; i++) { pill.levels[i] = 0; pill.bars[i] = 4; }
            draw();
            ShowWindow(pill.window, SW_SHOWNOACTIVATE);
        }
    }
    wakeUp();
}

void mw_pill_levels(const float *levels, int32_t count) {
    for (int i = 0; i < 14 && i < count; i++) pill.levels[i] = levels[i];
    if (pill.state == MW_PILL_LISTENING || pill.state == MW_PILL_FINISHING) wakeUp();
}
