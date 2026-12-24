// Blood's macOS shell hands right clicks to AppKit and never to the app, although the rest of the
// library knows what to do with them. This puts them in the same queue as left clicks.
#import <AppKit/AppKit.h>
#include <math.h>
#include <stdint.h>

// From Blood's ui_host_abi_gen.h.
extern uint64_t blood_ui_post_event(uint64_t host, uint64_t kind, uint64_t mods, int64_t a, int64_t b);
extern float blood_ui_ui_scale(uint64_t host);

enum { EV_DOWN = 4, EV_UP = 5, BUTTON_RIGHT = 1 << 16 };

// Blood's own content view, UiMetalView.
@protocol VeinBloodView
@property (nonatomic, assign) uint64_t shellHandle;
@end

static NSView *blood_view_at(NSEvent *e) {
    NSView *root = e.window.contentView;
    if (!root) return nil;
    NSView *v = [root hitTest:[root.superview convertPoint:e.locationInWindow fromView:nil]];
    return [v respondsToSelector:@selector(shellHandle)] ? v : nil;
}

static uint64_t mods_of(NSEvent *e) {
    NSEventModifierFlags f = e.modifierFlags;
    return ((f & NSEventModifierFlagCommand) ? 1u : 0u) | ((f & NSEventModifierFlagShift) ? 2u : 0u)
         | ((f & NSEventModifierFlagOption) ? 4u : 0u) | ((f & NSEventModifierFlagControl) ? 8u : 0u);
}

/// Starts delivering right clicks. Calling it again does nothing.
void vein_watch_right_clicks(void) {
    static id monitor = nil;
    // A release goes to the view that took the press, wherever the pointer is by then.
    static __weak NSView *pressed = nil;
    if (monitor || !NSApp) return;
    monitor = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskRightMouseDown | NSEventMaskRightMouseUp
                                                    handler:^NSEvent *(NSEvent *e) {
        bool down = e.type == NSEventTypeRightMouseDown;
        NSView *view = down ? blood_view_at(e) : pressed;
        pressed = down ? view : nil;
        if (!view) return e;
        uint64_t host = ((id<VeinBloodView>)view).shellHandle;
        double scale = blood_ui_ui_scale(host);
        NSPoint at = [view convertPoint:e.locationInWindow fromView:nil];
        // Positions travel in sixteenths of a point.
        blood_ui_post_event(host, down ? EV_DOWN : EV_UP, mods_of(e) | BUTTON_RIGHT,
                            lround(at.x / scale * 16.0), lround(at.y / scale * 16.0));
        return nil;
    }];
}
