#import <UIKit/UIKit.h>
#import <GameController/GameController.h>

@interface FakeTouch : UITouch
@property CGPoint pt;
@property (weak) UIView *v;
@property UITouchPhase ph;
@end
@implementation FakeTouch
- (CGPoint)locationInView:(UIView *)x { return self.pt; }
- (CGPoint)previousLocationInView:(UIView *)x { return self.pt; }
- (UIView *)view { return self.v; }
- (UITouchPhase)phase { return self.ph; }
- (NSTimeInterval)timestamp { return NSProcessInfo.processInfo.systemUptime; }
@end

static UIView *FindGL(UIView *v) {
  if ([NSStringFromClass(v.class) containsString:@"EAGLView"]) return v;
  for (UIView *s in v.subviews) { UIView *r = FindGL(s); if (r) return r; }
  return nil;
}

static FakeTouch *touch; static BOOL down;

static void Press(BOOL p) {
  if (p == down) return;
  down = p;
  dispatch_async(dispatch_get_main_queue(), ^{
    UIWindow *w = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
      if ([s isKindOfClass:UIWindowScene.class])
        w = ((UIWindowScene *)s).windows.firstObject;
    UIView *gl = FindGL(w);
    if (!gl) return;
    if (p) {
      touch = [FakeTouch new];
      touch.v = gl;
      touch.pt = CGPointMake(gl.bounds.size.width/2, gl.bounds.size.height/2);
      touch.ph = UITouchPhaseBegan;
      [gl touchesBegan:[NSSet setWithObject:touch] withEvent:nil];
    } else if (touch) {
      touch.ph = UITouchPhaseEnded;
      [gl touchesEnded:[NSSet setWithObject:touch] withEvent:nil];
      touch = nil;
    }
  });
}

static void Hook(GCController *c) {
  c.extendedGamepad.valueChangedHandler = ^(GCExtendedGamepad *g, GCControllerElement *e) {
    Press(g.buttonA.pressed || g.buttonB.pressed || g.leftShoulder.pressed ||
          g.rightShoulder.pressed || g.leftTrigger.pressed || g.rightTrigger.pressed);
  };
}

__attribute__((constructor)) static void init(void) {
  [NSNotificationCenter.defaultCenter addObserverForName:GCControllerDidConnectNotification
    object:nil queue:nil usingBlock:^(NSNotification *n){ Hook(n.object); }];
  for (GCController *c in GCController.controllers) Hook(c);
}