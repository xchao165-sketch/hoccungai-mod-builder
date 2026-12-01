#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <objc/runtime.h>
#import <ifaddrs.h>
#import <arpa/inet.h>
#import <net/if.h>

@class HOSwitch;
@class HOTile;
@class HOAIHandler;

#define HO_MENU_TAG 981372
#define HO_ICON_TAG 981373
#define HO_ALPHA_LABEL_TAG 981374
#define HO_SIZE_LABEL_TAG 981375
#define HO_ENDPOINT_FIELD_TAG 981376
#define HO_MODEL_FIELD_TAG 981377
#define HO_KEY_FIELD_TAG 981378
#define HO_PANEL_WIDTH 760.0
#define HO_PANEL_HEIGHT 440.0
#define HO_SIDEBAR_WIDTH 76.0
#define HO_MIN_SCALE 0.55
#define HO_DEFAULT_SCALE 1.0
#define HO_STATUS_LABEL_TAG 981379
#define HO_ICON_SIZE 56.0
#define HO_OPACITY_BG_TAG 981380
#define HO_OPACITY_CARD_TAG 981381
#define HO_OPACITY_SIDEBAR_TAG 981382

static NSString *const HOIconImageURL = @"https://imgs.search.brave.com/Gll420MeLwA4SVJxJEp_QrJQbBsytXon6-FLTXpSt08/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMucGV4ZWxzLmNv/bS9waG90b3MvMzg4/MDA0OS9wZXhlbHMt/cGhvdG8tMzg4MDA0/OS5qcGVnP2NzPXRp/bnlzcmdiJmRwcj0x/Jnc9NTAw";

@interface HOOverlayWindow : UIWindow
@end

@implementation HOOverlayWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return hit == self ? nil : hit;
}
@end

@interface HOMenu : NSObject
+ (void)show;
+ (void)redraw;
+ (void)redrawIfVisible;
+ (void)hide;
+ (void)installGesture;
+ (void)handlePan:(UIPanGestureRecognizer *)gesture;
+ (void)handlePinch:(UIPinchGestureRecognizer *)gesture;
+ (void)handleIconPan:(UIPanGestureRecognizer *)gesture;
+ (void)minimize;
+ (void)restore;
+ (void)resetZoom;
+ (UIColor *)textColor;
+ (UIColor *)accentTextColor;
+ (void)applyOpacity;
+ (UIView *)menuPanel;
+ (UITextField *)textFieldWithPlaceholder:(NSString *)placeholder frame:(CGRect)frame tag:(NSInteger)tag secure:(BOOL)secure;
+ (void)showFunctions;
+ (void)showSettings;
+ (void)showAccount;
+ (void)toggleStreamMode;
+ (void)solveQuestion;
+ (void)showQuestionList;
+ (void)showAIHistory;
+ (void)configChanged:(UITextField *)field;
+ (void)copyAIResult;
+ (void)captureQuestion;
+ (void)HOFetchQuestionText:(void (^)(NSString *))completion;
+ (void)saveQuestion;
+ (void)resetSession;
+ (void)alphaChanged:(UISlider *)slider;
+ (void)sizeChanged:(UISlider *)slider;
+ (void)languageChanged:(UISegmentedControl *)control;
+ (void)selectColor:(UIButton *)button;
+ (void)useDarkTheme;
+ (void)useLightTheme;
+ (void)closePanel;
+ (void)hidePanelOnly;
+ (void)hideAll;
+ (void)hideForCapture;
+ (void)restoreAfterCapture;
+ (UIWindow *)appWindow;
+ (CGPoint)baseMenuCenter;
+ (CGPoint)menuCenter;
+ (CGPoint)floatingIconCenter;
+ (UIButton *)floatingIcon;
+ (void)loadIconImageForButton:(UIButton *)button;
+ (UIViewController *)topViewController;
+ (void)change:(HOSwitch *)sender;
+ (void)toggleTile:(HOTile *)sender;
+ (HOTile *)tileWithTitle:(NSString *)title index:(NSInteger)index frame:(CGRect)frame;
+ (void)switchTab:(NSInteger)tab;
+ (void)switchTabButton:(UIButton *)button;
+ (void)toggleAllParent;
+ (void)toggleAIParent;
+ (void)toggleBypassParent;
+ (void)expandGroupButton:(UIButton *)button;
+ (void)toggleAPISection;
+ (void)languageTapped;
+ (void)buildFeaturePageInView:(UIScrollView *)view accent:(UIColor *)accent off:(UIColor *)off card:(UIColor *)card;
+ (CGFloat)buildGroupInView:(UIScrollView *)view y:(CGFloat)y group:(NSInteger)group title:(NSString *)title accent:(UIColor *)accent off:(UIColor *)off card:(UIColor *)card toggles:(NSArray<NSNumber *> *)toggles actions:(NSArray<NSArray *> *)actions;
+ (void)buildSettingsPageInView:(UIScrollView *)view accent:(UIColor *)accent card:(UIColor *)card;
+ (void)buildAccountPageInView:(UIScrollView *)view accent:(UIColor *)accent card:(UIColor *)card;
+ (void)allOn;
+ (void)allOff;
@end

typedef NS_ENUM(NSInteger, HOToggle) {
    HOToggleScreenshot = 0,
    HOToggleRecord,
    HOToggleLogout,
    HOToggleSessionJS,
    HOToggleLockWarning,
    HOToggleOnlineStatus,
    HOToggleDetectHook,
    HOToggleFakeDevice,
    HOToggleClipboardLog,
    HOToggleFocusBlur,
    HOToggleAutoFill,
    HOToggleAutoSelect,
    HOToggleCaptureQuestion,
    HOToggleSaveQuestion,
    HOToggleResetSession,
    HOToggleCount
};

typedef NS_ENUM(NSInteger, HOAIProvider) {
    HOAIProviderOpenAI = 0,
    HOAIProviderGemini,
    HOAIProviderAnthropic,
    HOAIProviderOpenRouter,
    HOAIProviderGroq,
    HOAIProviderXAI,
    HOAIProviderUnknown
};

static BOOL hoStates[HOToggleCount] = {NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, YES, YES, YES, YES, NO};
static IMP HOOrigAddObserverBlock;
static IMP HOOrigAddObserverTarget;
static IMP HOOrigAddScriptHandler;
static IMP HOOrigRemoveScriptHandler;
static IMP HOOrigEvaluateJS;
static IMP HOOrigPresentVC;
static NSMutableDictionary<NSString *, NSValue *> *hoPluginOriginals;
static NSMutableDictionary<NSString *, NSValue *> *hoLifecycleOriginals;
static NSMutableArray<NSMutableDictionary *> *hoBlockObservers;
static NSMutableArray<NSMutableDictionary *> *hoTargetObservers;
static NSHashTable<WKUserContentController *> *hoScriptControllers;
static NSMutableSet<NSValue *> *hoHookedMethods;
static UITapGestureRecognizer *hoGesture;
static id hoGestureTarget;
static UIWindow *hoMenuWindow;
static CGPoint hoMenuOffset = {0.0, 0.0};
static CGPoint hoPanStartCenter = {0.0, 0.0};
static CGFloat hoMenuScale = HO_DEFAULT_SCALE;
static CGFloat hoPinchStartScale = HO_DEFAULT_SCALE;
static CGPoint hoIconCenter = {0.0, 0.0};
static CGPoint hoIconPanStart = {0.0, 0.0};
static BOOL hoIconDidPan = NO;
static BOOL hoIconVisible = NO;
static BOOL hoStreamMode = NO;
static CGFloat hoMenuAlpha = 1.0;
static NSInteger hoLanguage = 0;
static NSInteger hoTheme = 0;
static NSInteger hoTab = 0;
static NSInteger hoAccentColorIndex = 4;
static NSTimeInterval hoLastTapTime = 0;
static IMP HOOrigJSONObject;
static IMP HOOrigFileExists;
static IMP HOOrigPasteboardString;
static IMP HOOrigPasteboardSetString;
static IMP HOOrigPasteboardSetData;
static IMP HOOrigUIDeviceModel;
static IMP HOOrigUIDeviceVersion;
static IMP HOOrigUIDeviceName;
static IMP HOOrigUIDeviceVUUID;
static IMP HOOrigMethodChannel;
static HOAIHandler *hoAIHandler;
static WKWebView *hoLastWebView;
static NSMutableArray<NSDictionary *> *hoQuestionSets;
static dispatch_queue_t hoQuestionQueue;
static NSHashTable<WKUserContentController *> *hoAIRegisteredControllers;
static NSString *hoAIEndpoint = @"";
static NSString *hoAIModel = @"gpt-4o-mini";
static NSString *hoAIKey = @"";
static NSString *hoAIResult = @"";
static NSString *hoFakeUUID;
static BOOL hoAIbusy = NO;
static BOOL hoSolveButtonInjected = NO;
static BOOL hoCaptureHidden = NO;
static BOOL hoAPIShown = NO;
static NSInteger hoExpandedGroup = 1;

static NSString *const HOAIEndpointKey = @"fenix.ai.endpoint";
static NSString *const HOAIModelKey = @"fenix.ai.model";
static NSString *const HOAIKeyKey = @"fenix.ai.key";
static NSString *const HOSavedQuestionsKey = @"fenix.saved.questions";

static CGSize HOGeometryBounds(void) {
    CGSize size = [HOMenu appWindow].bounds.size;
    if (size.width < 1.0 || size.height < 1.0) {
        size = UIScreen.mainScreen.bounds.size;
    }
    return size;
}

static UIScrollView *HOContentScrollView(UIView *panel) {
    if (![panel isKindOfClass:UIVisualEffectView.class]) {
        return nil;
    }
    for (UIView *view in ((UIVisualEffectView *)panel).contentView.subviews) {
        if ([view isKindOfClass:UIScrollView.class]) {
            return (UIScrollView *)view;
        }
    }
    return nil;
}

static BOOL HOUnblocked(HOToggle toggle) {
    return hoStates[toggle];
}

static NSString *HOLocalized5(NSString *vietnamese, NSString *english, NSString *chinese, NSString *french, NSString *spanish) {
    if (hoLanguage == 1) {
        return english;
    }
    if (hoLanguage == 2) {
        return chinese;
    }
    if (hoLanguage == 3) {
        return french.length > 0 ? french : english;
    }
    if (hoLanguage == 4) {
        return spanish.length > 0 ? spanish : english;
    }
    return vietnamese;
}

static NSString *HOLocalized(NSString *vietnamese, NSString *english, NSString *chinese) {
    return HOLocalized5(vietnamese, english, chinese, english, english);
}

static NSString *HOFeatureTitle(HOToggle toggle) {
    switch (toggle) {
        case HOToggleScreenshot:
            return HOLocalized5(@"Chụp màn hình", @"Screenshot", @"截图", @"Capture", @"Captura");
        case HOToggleRecord:
            return HOLocalized5(@"Quay màn hình", @"Screen record", @"录屏", @"Enregistrer", @"Grabar");
        case HOToggleLogout:
            return HOLocalized5(@"Logout", @"Logout", @"退出", @"Déconnexion", @"Cerrar sesión");
        case HOToggleSessionJS:
            return HOLocalized5(@"Session device", @"Session device", @"会话设备", @"Session appareil", @"Sesión dispositivo");
        case HOToggleLockWarning:
            return HOLocalized5(@"Rời bài", @"Leave page", @"离开页面", @"Quitter", @"Salir");
        case HOToggleOnlineStatus:
            return HOLocalized5(@"Ẩn online status", @"Hide online status", @"隐藏在线状态", @"Masquer en ligne", @"Ocultar en línea");
        case HOToggleDetectHook:
            return HOLocalized5(@"Ẩn jailbreak", @"Hide jailbreak", @"隐藏越狱", @"Masquer jailbreak", @"Ocultar jailbreak");
        case HOToggleFakeDevice:
            return HOLocalized5(@"Fake device", @"Fake device", @"伪造设备", @"Appareil fictif", @"Dispositivo falso");
        case HOToggleClipboardLog:
            return HOLocalized5(@"Ẩn clipboard", @"Hide clipboard", @"隐藏剪贴板", @"Masquer presse-papiers", @"Ocultar portapapeles");
        case HOToggleFocusBlur:
            return HOLocalized5(@"Ẩn focus", @"Hide focus", @"隐藏焦点", @"Masquer focus", @"Ocultar foco");
        case HOToggleAutoFill:
            return HOLocalized5(@"Tự động điền đáp án", @"Auto fill answer", @"自动填答案", @"Remplir la réponse", @"Rellenar respuesta");
        case HOToggleAutoSelect:
            return HOLocalized5(@"Tự bấm đáp án", @"Auto select answer", @"自动选择答案", @"Sélectionner la réponse", @"Seleccionar respuesta");
        case HOToggleCaptureQuestion:
            return HOLocalized5(@"Chụp đề", @"Capture question", @"截取题目", @"Capturer la question", @"Capturar pregunta");
        case HOToggleSaveQuestion:
            return HOLocalized5(@"Lưu câu hỏi", @"Save question", @"保存题目", @"Enregistrer la question", @"Guardar pregunta");
        case HOToggleResetSession:
            return HOLocalized5(@"Reset session", @"Reset session", @"重置会话", @"Réinitialiser", @"Reiniciar sesión");
        default:
            return @"";
    }
}

static NSArray<NSNumber *> *HOFeatureIndicesForGroup(NSInteger group) {
    if (group == 1) {
        return @[@(HOToggleScreenshot), @(HOToggleRecord), @(HOToggleLogout), @(HOToggleSessionJS), @(HOToggleLockWarning), @(HOToggleFocusBlur), @(HOToggleCaptureQuestion), @(HOToggleSaveQuestion), @(HOToggleResetSession)];
    }
    if (group == 2) {
        return @[@(HOToggleAutoFill), @(HOToggleAutoSelect)];
    }
    return @[@(HOToggleOnlineStatus), @(HOToggleDetectHook), @(HOToggleFakeDevice), @(HOToggleClipboardLog)];
}

static HOAIProvider HOAIProviderForKey(NSString *key) {
    NSString *upper = key.uppercaseString;
    if ([upper hasPrefix:@"SK-ANT-"]) {
        return HOAIProviderAnthropic;
    }
    if ([upper hasPrefix:@"AIZA"]) {
        return HOAIProviderGemini;
    }
    if ([upper hasPrefix:@"SK-OR-"]) {
        return HOAIProviderOpenRouter;
    }
    if ([upper hasPrefix:@"GSK_"]) {
        return HOAIProviderGroq;
    }
    if ([upper hasPrefix:@"XAI-"]) {
        return HOAIProviderXAI;
    }
    if ([upper hasPrefix:@"SK-"]) {
        return HOAIProviderOpenAI;
    }
    return HOAIProviderUnknown;
}

static NSString *HOAIEndpointForProvider(HOAIProvider provider) {
    switch (provider) {
        case HOAIProviderGemini:
            return @"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent";
        case HOAIProviderAnthropic:
            return @"https://api.anthropic.com/v1/messages";
        case HOAIProviderOpenRouter:
            return @"https://openrouter.ai/api/v1/chat/completions";
        case HOAIProviderGroq:
            return @"https://api.groq.com/openai/v1/chat/completions";
        case HOAIProviderXAI:
            return @"https://api.x.ai/v1/chat/completions";
        default:
            return @"https://api.openai.com/v1/chat/completions";
    }
}

static NSString *HOAIModelForProvider(HOAIProvider provider) {
    switch (provider) {
        case HOAIProviderGemini:
            return @"gemini-2.0-flash";
        case HOAIProviderAnthropic:
            return @"claude-3-5-haiku-latest";
        case HOAIProviderOpenRouter:
            return @"openai/gpt-4o-mini";
        case HOAIProviderGroq:
            return @"llama-3.3-70b-versatile";
        case HOAIProviderXAI:
            return @"grok-3-mini";
        default:
            return @"gpt-4o-mini";
    }
}

static NSString *HOAIProviderName(HOAIProvider provider) {
    switch (provider) {
        case HOAIProviderGemini:
            return @"Gemini";
        case HOAIProviderAnthropic:
            return @"Anthropic";
        case HOAIProviderOpenRouter:
            return @"OpenRouter";
        case HOAIProviderGroq:
            return @"Groq";
        case HOAIProviderXAI:
            return @"xAI";
        case HOAIProviderOpenAI:
            return @"OpenAI";
        default:
            return HOLocalized5(@"Tự động", @"Auto", @"自动", @"Auto", @"Auto");
    }
}

static void HOLoadAIConfig(void) {
    NSString *key = [NSUserDefaults.standardUserDefaults stringForKey:HOAIKeyKey] ?: @"";
    HOAIProvider provider = HOAIProviderForKey(key);
    hoAIKey = key;
    hoAIEndpoint = HOAIEndpointForProvider(provider);
    hoAIModel = HOAIModelForProvider(provider);
}

static void HOSaveAIConfig(void) {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults setObject:hoAIEndpoint ?: @"" forKey:HOAIEndpointKey];
    [defaults setObject:hoAIModel ?: @"gpt-4o-mini" forKey:HOAIModelKey];
    [defaults setObject:hoAIKey ?: @"" forKey:HOAIKeyKey];
    [defaults synchronize];
}

static void HOApplyAIKey(NSString *key) {
    hoAIKey = [key stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    HOAIProvider provider = HOAIProviderForKey(hoAIKey);
    hoAIEndpoint = HOAIEndpointForProvider(provider);
    hoAIModel = HOAIModelForProvider(provider);
    HOSaveAIConfig();
}

static UIColor *HOAccentColor(void) {
    NSArray<UIColor *> *colors = @[
        [UIColor colorWithWhite:1.0 alpha:1.0],
        [UIColor colorWithRed:0.30 green:0.86 blue:0.52 alpha:1.0],
        [UIColor colorWithRed:0.95 green:0.25 blue:0.25 alpha:1.0],
        [UIColor colorWithRed:0.66 green:0.42 blue:0.98 alpha:1.0],
        [UIColor colorWithRed:240.0 / 255.0 green:68.0 / 255.0 blue:29.0 / 255.0 alpha:1.0],
        [UIColor colorWithRed:1.0 green:0.78 blue:0.18 alpha:1.0],
        [UIColor colorWithRed:0.18 green:0.78 blue:0.95 alpha:1.0]
    ];
    return colors[(NSUInteger)hoAccentColorIndex % colors.count];
}

static CGFloat HOAccentLuminance(void) {
    CGFloat red = 1.0;
    CGFloat green = 1.0;
    CGFloat blue = 1.0;
    CGFloat alpha = 1.0;
    if (![HOAccentColor() getRed:&red green:&green blue:&blue alpha:&alpha]) {
        return 1.0;
    }
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
}

static UIColor *HOAccentTextColor(void) {
    return HOAccentLuminance() > 0.62 ? [UIColor colorWithWhite:0.08 alpha:1.0] : UIColor.whiteColor;
}

typedef NS_ENUM(NSInteger, HOIconGlyph) {
    HOIconGlyphEye = 0,
    HOIconGlyphSettings,
    HOIconGlyphUser,
    HOIconGlyphSun,
    HOIconGlyphMoon,
    HOIconGlyphX,
    HOIconGlyphChevronUp,
    HOIconGlyphChevronDown,
    HOIconGlyphCheck,
    HOIconGlyphMinus,
    HOIconGlyphRotateCcw,
    HOIconGlyphMonitor,
    HOIconGlyphKey,
    HOIconGlyphGlobe,
    HOIconGlyphGrid
};

static NSCache<NSString *, UIImage *> *hoIconCache;
static CGFloat hoIconRenderSize = 24.0;

static void HOIconAddLine(UIBezierPath *path, CGPoint from, CGPoint to) {
    [path moveToPoint:from];
    [path addLineToPoint:to];
}

static void HOIconAddCircle(UIBezierPath *path, CGPoint center, CGFloat radius) {
    [path moveToPoint:CGPointMake(center.x + radius, center.y)];
    [path addArcWithCenter:center radius:radius startAngle:0.0 endAngle:2.0 * M_PI clockwise:YES];
}

static void HOIconStrokePath(UIBezierPath *path) {
    path.lineWidth = 2.0 * (24.0 / hoIconRenderSize);
    path.lineCapStyle = kCGLineCapRound;
    path.lineJoinStyle = kCGLineJoinRound;
    [path stroke];
}

static void HOIconDrawGlyph(HOIconGlyph glyph) {
    UIBezierPath *path = [UIBezierPath bezierPath];
    switch (glyph) {
        case HOIconGlyphEye: {
            [path moveToPoint:CGPointMake(2.0, 12.0)];
            [path addCurveToPoint:CGPointMake(12.0, 5.0) controlPoint1:CGPointMake(4.5, 7.0) controlPoint2:CGPointMake(8.0, 5.0)];
            [path addCurveToPoint:CGPointMake(22.0, 12.0) controlPoint1:CGPointMake(16.0, 5.0) controlPoint2:CGPointMake(19.5, 7.0)];
            [path addCurveToPoint:CGPointMake(12.0, 19.0) controlPoint1:CGPointMake(19.5, 17.0) controlPoint2:CGPointMake(16.0, 19.0)];
            [path addCurveToPoint:CGPointMake(2.0, 12.0) controlPoint1:CGPointMake(8.0, 19.0) controlPoint2:CGPointMake(4.5, 17.0)];
            HOIconAddCircle(path, CGPointMake(12.0, 12.0), 3.0);
            break;
        }
        case HOIconGlyphSettings: {
            HOIconAddLine(path, CGPointMake(3.0, 6.0), CGPointMake(21.0, 6.0));
            HOIconAddLine(path, CGPointMake(3.0, 12.0), CGPointMake(21.0, 12.0));
            HOIconAddLine(path, CGPointMake(3.0, 18.0), CGPointMake(21.0, 18.0));
            HOIconAddCircle(path, CGPointMake(9.0, 6.0), 2.0);
            HOIconAddCircle(path, CGPointMake(15.0, 12.0), 2.0);
            HOIconAddCircle(path, CGPointMake(9.0, 18.0), 2.0);
            break;
        }
        case HOIconGlyphUser: {
            HOIconAddCircle(path, CGPointMake(12.0, 8.0), 4.0);
            [path moveToPoint:CGPointMake(4.0, 21.0)];
            [path addCurveToPoint:CGPointMake(12.0, 15.0) controlPoint1:CGPointMake(5.0, 17.0) controlPoint2:CGPointMake(8.0, 15.0)];
            [path addCurveToPoint:CGPointMake(20.0, 21.0) controlPoint1:CGPointMake(16.0, 15.0) controlPoint2:CGPointMake(19.0, 17.0)];
            break;
        }
        case HOIconGlyphSun: {
            HOIconAddCircle(path, CGPointMake(12.0, 12.0), 4.0);
            for (NSInteger index = 0; index < 8; index++) {
                CGFloat angle = (CGFloat)index * M_PI / 4.0;
                CGFloat dx = cos(angle);
                CGFloat dy = sin(angle);
                HOIconAddLine(path,
                              CGPointMake(12.0 + dx * 7.0, 12.0 + dy * 7.0),
                              CGPointMake(12.0 + dx * 10.0, 12.0 + dy * 10.0));
            }
            break;
        }
        case HOIconGlyphMoon: {
            [path moveToPoint:CGPointMake(20.5, 14.5)];
            [path addCurveToPoint:CGPointMake(9.5, 3.5) controlPoint1:CGPointMake(19.5, 8.0) controlPoint2:CGPointMake(15.0, 3.5)];
            [path addCurveToPoint:CGPointMake(20.5, 14.5) controlPoint1:CGPointMake(4.5, 3.5) controlPoint2:CGPointMake(6.0, 20.5)];
            break;
        }
        case HOIconGlyphX: {
            HOIconAddLine(path, CGPointMake(5.0, 5.0), CGPointMake(19.0, 19.0));
            HOIconAddLine(path, CGPointMake(19.0, 5.0), CGPointMake(5.0, 19.0));
            break;
        }
        case HOIconGlyphChevronUp: {
            [path moveToPoint:CGPointMake(6.0, 15.0)];
            [path addLineToPoint:CGPointMake(12.0, 9.0)];
            [path addLineToPoint:CGPointMake(18.0, 15.0)];
            break;
        }
        case HOIconGlyphChevronDown: {
            [path moveToPoint:CGPointMake(6.0, 9.0)];
            [path addLineToPoint:CGPointMake(12.0, 15.0)];
            [path addLineToPoint:CGPointMake(18.0, 9.0)];
            break;
        }
        case HOIconGlyphCheck: {
            [path moveToPoint:CGPointMake(5.0, 13.0)];
            [path addLineToPoint:CGPointMake(10.0, 18.0)];
            [path addLineToPoint:CGPointMake(19.0, 7.0)];
            break;
        }
        case HOIconGlyphMinus: {
            HOIconAddLine(path, CGPointMake(5.0, 12.0), CGPointMake(19.0, 12.0));
            break;
        }
        case HOIconGlyphRotateCcw: {
            [path addArcWithCenter:CGPointMake(12.0, 12.0) radius:8.0 startAngle:M_PI * 0.35 endAngle:M_PI * 1.85 clockwise:NO];
            HOIconAddLine(path, CGPointMake(5.5, 8.0), CGPointMake(5.0, 14.0));
            HOIconAddLine(path, CGPointMake(5.5, 8.0), CGPointMake(11.0, 9.0));
            break;
        }
        case HOIconGlyphMonitor: {
            HOIconStrokePath([UIBezierPath bezierPathWithRect:CGRectMake(3.0, 4.0, 18.0, 12.0)]);
            HOIconAddLine(path, CGPointMake(8.0, 21.0), CGPointMake(16.0, 21.0));
            HOIconAddLine(path, CGPointMake(12.0, 16.0), CGPointMake(12.0, 21.0));
            break;
        }
        case HOIconGlyphKey: {
            HOIconAddCircle(path, CGPointMake(8.0, 15.0), 4.0);
            HOIconAddLine(path, CGPointMake(11.0, 12.0), CGPointMake(20.0, 3.0));
            HOIconAddLine(path, CGPointMake(17.0, 6.0), CGPointMake(19.0, 8.0));
            HOIconAddLine(path, CGPointMake(14.0, 9.0), CGPointMake(16.0, 11.0));
            break;
        }
        case HOIconGlyphGlobe: {
            HOIconAddCircle(path, CGPointMake(12.0, 12.0), 9.0);
            HOIconStrokePath([UIBezierPath bezierPathWithOvalInRect:CGRectMake(3.0, 7.5, 18.0, 9.0)]);
            HOIconAddLine(path, CGPointMake(3.0, 12.0), CGPointMake(21.0, 12.0));
            break;
        }
        case HOIconGlyphGrid: {
            HOIconStrokePath([UIBezierPath bezierPathWithRoundedRect:CGRectMake(3.0, 3.0, 7.0, 7.0) cornerRadius:1.5]);
            HOIconStrokePath([UIBezierPath bezierPathWithRoundedRect:CGRectMake(14.0, 3.0, 7.0, 7.0) cornerRadius:1.5]);
            HOIconStrokePath([UIBezierPath bezierPathWithRoundedRect:CGRectMake(3.0, 14.0, 7.0, 7.0) cornerRadius:1.5]);
            HOIconStrokePath([UIBezierPath bezierPathWithRoundedRect:CGRectMake(14.0, 14.0, 7.0, 7.0) cornerRadius:1.5]);
            break;
        }
    }
    HOIconStrokePath(path);
}

static UIImage *HOIconImage(HOIconGlyph glyph, CGFloat size) {
    CGFloat pointSize = size > 0.0 ? size : 24.0;
    if (!hoIconCache) {
        hoIconCache = [NSCache new];
    }
    NSString *key = [NSString stringWithFormat:@"%ld-%.1f", (long)glyph, pointSize];
    UIImage *cached = [hoIconCache objectForKey:key];
    if (cached) {
        return cached;
    }
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(pointSize, pointSize), NO, 0.0);
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (context) {
        CGContextScaleCTM(context, pointSize / 24.0, pointSize / 24.0);
        CGContextSetLineCap(context, kCGLineCapRound);
        CGContextSetLineJoin(context, kCGLineJoinRound);
        CGContextSetLineWidth(context, 2.0 * (24.0 / pointSize));
        [[UIColor whiteColor] setStroke];
        hoIconRenderSize = pointSize;
        HOIconDrawGlyph(glyph);
        hoIconRenderSize = 24.0;
    }
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    if (image) {
        [hoIconCache setObject:image forKey:key];
    }
    return image;
}

static NSString *HOIconAccessibilityLabel(HOIconGlyph glyph) {
    switch (glyph) {
        case HOIconGlyphEye: return @"Functions";
        case HOIconGlyphSettings: return @"Settings";
        case HOIconGlyphUser: return @"Account";
        case HOIconGlyphSun:
        case HOIconGlyphMoon: return @"Theme";
        case HOIconGlyphX: return @"Close";
        case HOIconGlyphChevronUp: return @"Collapse";
        case HOIconGlyphChevronDown: return @"Expand";
        case HOIconGlyphCheck: return @"Toggle all";
        case HOIconGlyphMinus: return @"Minimize";
        case HOIconGlyphRotateCcw: return @"Reset zoom";
        case HOIconGlyphMonitor: return @"Capture";
        case HOIconGlyphKey: return @"Security";
        case HOIconGlyphGlobe: return @"Language";
        case HOIconGlyphGrid: return @"More";
    }
    return @"Icon";
}

static UIButton *HOIconButton(HOIconGlyph glyph, NSString *title, CGRect frame, id target, SEL action, BOOL selected) {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = frame;
    UIColor *accent = HOAccentColor();
    UIColor *foreground = selected ? (hoTheme == 0 ? accent : HOAccentTextColor()) : [HOMenu textColor];
    BOOL labeled = title.length > 0;
    [button setImage:HOIconImage(glyph, labeled ? 18.0 : 16.0) forState:UIControlStateNormal];
    button.tintColor = foreground;
    button.imageView.tintColor = foreground;
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:foreground forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:labeled ? 9.0 : 10.0 weight:UIFontWeightMedium];
    button.titleLabel.numberOfLines = 1;
    button.backgroundColor = selected ? [accent colorWithAlphaComponent:0.20] : [UIColor colorWithWhite:hoTheme == 0 ? 1.0 : 0.0 alpha:hoTheme == 0 ? 0.07 : 0.05];
    button.layer.cornerRadius = labeled ? 9.0 : 8.0;
    button.layer.borderWidth = selected ? 1.0 : 0.5;
    button.layer.borderColor = selected ? accent.CGColor : [UIColor colorWithWhite:hoTheme == 0 ? 1.0 : 0.0 alpha:hoTheme == 0 ? 0.12 : 0.10].CGColor;
    if (labeled) {
        button.imageEdgeInsets = UIEdgeInsetsMake(-8.0, 0.0, 8.0, 0.0);
        button.titleEdgeInsets = UIEdgeInsetsMake(10.0, 0.0, -10.0, 0.0);
    }
    button.accessibilityLabel = labeled ? title : HOIconAccessibilityLabel(glyph);
    if (target && action) {
        [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    }
    return button;
}

static UIImageView *HOIconView(HOIconGlyph glyph, CGFloat size, UIColor *color) {
    UIImageView *view = [[UIImageView alloc] initWithFrame:CGRectMake(0.0, 0.0, size, size)];
    view.image = HOIconImage(glyph, size);
    view.tintColor = color ?: [HOMenu textColor];
    view.contentMode = UIViewContentModeScaleAspectFit;
    view.backgroundColor = UIColor.clearColor;
    return view;
}

static void HOIconAttachTrailingIcon(UIButton *button, HOIconGlyph glyph, UIColor *color) {
    button.titleEdgeInsets = UIEdgeInsetsMake(0.0, 0.0, 0.0, 18.0);
    UIImageView *view = HOIconView(glyph, 14.0, color);
    view.frame = CGRectMake(CGRectGetWidth(button.bounds) - 22.0, (CGRectGetHeight(button.bounds) - 14.0) / 2.0, 14.0, 14.0);
    [button addSubview:view];
}

static HOIconGlyph HOIconForToggle(HOToggle toggle) {
    switch (toggle) {
        case HOToggleScreenshot:
        case HOToggleOnlineStatus:
        case HOToggleFocusBlur:
            return HOIconGlyphEye;
        case HOToggleRecord:
        case HOToggleCaptureQuestion:
            return HOIconGlyphMonitor;
        case HOToggleLogout:
            return HOIconGlyphX;
        case HOToggleSessionJS:
        case HOToggleClipboardLog:
            return HOIconGlyphGlobe;
        case HOToggleLockWarning:
            return HOIconGlyphKey;
        case HOToggleDetectHook:
            return HOIconGlyphSettings;
        case HOToggleFakeDevice:
            return HOIconGlyphUser;
        case HOToggleAutoFill:
        case HOToggleAutoSelect:
        case HOToggleSaveQuestion:
            return HOIconGlyphCheck;
        case HOToggleResetSession:
            return HOIconGlyphRotateCcw;
        default:
            return HOIconGlyphGrid;
    }
}

static HOIconGlyph HOIconForActionSelector(NSString *selectorName) {
    if ([selectorName isEqualToString:NSStringFromSelector(@selector(captureQuestion))]) {
        return HOIconGlyphMonitor;
    }
    if ([selectorName isEqualToString:NSStringFromSelector(@selector(saveQuestion))] ||
        [selectorName isEqualToString:NSStringFromSelector(@selector(copyAIResult))]) {
        return HOIconGlyphCheck;
    }
    if ([selectorName isEqualToString:NSStringFromSelector(@selector(resetSession))] ||
        [selectorName isEqualToString:NSStringFromSelector(@selector(showAIHistory))]) {
        return HOIconGlyphRotateCcw;
    }
    if ([selectorName isEqualToString:NSStringFromSelector(@selector(solveQuestion))]) {
        return HOIconGlyphSun;
    }
    if ([selectorName isEqualToString:NSStringFromSelector(@selector(showQuestionList))]) {
        return HOIconGlyphGrid;
    }
    if ([selectorName isEqualToString:NSStringFromSelector(@selector(toggleAPISection))]) {
        return HOIconGlyphSettings;
    }
    return HOIconGlyphGrid;
}

static NSString *HOFeatureDetail(HOToggle toggle, BOOL on) {
    if (!on) {
        return HOLocalized(@"Tắt: giữ bảo vệ của app", @"Off: keep app protection", @"关：保留应用防护");
    }
    switch (toggle) {
        case HOToggleScreenshot:
            return HOLocalized(@"Bật: chụp thường, không đen", @"On: screenshots work normally", @"开：正常截图，不黑屏");
        case HOToggleRecord:
            return HOLocalized(@"Bật: quay màn hình bình thường", @"On: screen recording works", @"开：可正常录屏");
        case HOToggleLogout:
            return HOLocalized(@"Bật: logout chạy lại", @"On: logout works", @"开：允许退出");
        case HOToggleSessionJS:
            return HOLocalized(@"Bật: session/device chạy lại", @"On: session/device works", @"开：允许会话与设备");
        case HOToggleLockWarning:
            return HOLocalized(@"Bật: không gắn cờ rời bài", @"On: no leave-page flag", @"开：不标记离开页面");
        case HOToggleOnlineStatus:
            return HOLocalized(@"Bật: ẩn trạng thái online", @"On: hide online status", @"开：隐藏在线状态");
        case HOToggleDetectHook:
            return HOLocalized(@"Bật: giấu jailbreak / hook", @"On: hide jailbreak / hook", @"开：隐藏越狱与注入");
        case HOToggleFakeDevice:
            return HOLocalized(@"Bật: fake model / UUID / iOS", @"On: fake model / UUID / iOS", @"开：伪造设备信息");
        case HOToggleClipboardLog:
            return HOLocalized(@"Bật: chặn clipboard / log", @"On: block clipboard / log", @"开：拦截剪贴板与日志");
        case HOToggleFocusBlur:
            return HOLocalized(@"Bật: ẩn focus khi rời app", @"On: hide focus when leaving", @"开：离开应用隐藏焦点");
        case HOToggleAutoFill:
            return HOLocalized(@"Bật: AI điền đáp án vào ô", @"On: AI fills the answer", @"开：AI 自动填写答案");
        case HOToggleAutoSelect:
            return HOLocalized(@"Bật: AI bấm chọn đáp án", @"On: AI selects the answer", @"开：AI 自动选择答案");
        case HOToggleCaptureQuestion:
            return HOLocalized(@"Bật: copy đề khi bấm Chụp đề", @"On: copy question on capture", @"开：截取题目时复制");
        case HOToggleSaveQuestion:
            return HOLocalized(@"Bật: lưu đề vào lịch sử", @"On: save question to history", @"开：保存题目到历史");
        case HOToggleResetSession:
            return HOLocalized(@"Bật: reset session khả dụng", @"On: reset session available", @"开：可重置会话");
        default:
            return HOLocalized(@"Bật: MOD đang mở", @"On: MOD is allowing this", @"开：MOD 正在放行");
    }
}

static NSSet<NSString *> *HOScreenshotNotificationNames(void) {
    return [NSSet setWithObjects:UIApplicationUserDidTakeScreenshotNotification, UIScreenCapturedDidChangeNotification, nil];
}

static NSSet<NSString *> *HORecordNotificationNames(void) {
    return [NSSet setWithObjects:UIScreenCapturedDidChangeNotification, nil];
}

static NSSet<NSString *> *HOLifecycleNotificationNames(void) {
    return [NSSet setWithObjects:UIApplicationWillResignActiveNotification, UIApplicationDidEnterBackgroundNotification, nil];
}

static NSSet<NSString *> *HOLogoutHandlerNames(void) {
    return [NSSet setWithObjects:@"app_dang_xuat", @"app_co_phien", @"app_khong_vao_duoc", nil];
}

static NSArray<NSString *> *HOBlockedJSMarkers(void) {
    return @[@"app_da_co_phien", @"app_khong_vao_duoc", @"app_dang_xuat", @"__luiTrongTrang"];
}

static NSArray<NSString *> *HOOnlineJSMarkers(void) {
    return @[@"status_online", @"presence", @"heartbeat", @"keep_alive", @"active_device_id"];
}

static NSArray<NSString *> *HOFakeDeviceJSMarkers(void) {
    return @[@"ph_thiet_bi_app_tu_app", @"stable_device_uuid", @"getDeviceInfo", @"device_info_plus"];
}

static NSArray<NSString *> *HOLogJSMarkers(void) {
    return @[@"fltConsoleMessage", @"console.log", @"debugPrint"];
}

static BOOL HOContainsMarker(NSString *script, NSArray<NSString *> *markers) {
    for (NSString *marker in markers) {
        if ([script containsString:marker]) {
            return YES;
        }
    }
    return NO;
}

static NSString *HOFakeUUIDString(void) {
    if (!hoFakeUUID) {
        hoFakeUUID = [NSUUID UUID].UUIDString;
    }
    return hoFakeUUID;
}

static BOOL HOIsJailbreakPath(NSString *path) {
    NSArray<NSString *> *markers = @[@"/Applications/Cydia.app", @"/Applications/Sileo.app", @"/bin/bash", @"/bin/sh", @"/usr/sbin/sshd", @"/etc/apt", @"/private/var/lib/apt", @"/private/var/lib/cydia", @"/Library/MobileSubstrate", @"/usr/lib/frida", @"frida-server"];
    for (NSString *marker in markers) {
        if ([path containsString:marker]) {
            return YES;
        }
    }
    return NO;
}

static BOOL HOJailbreakDetected(void) {
    NSFileManager *manager = NSFileManager.defaultManager;
    for (NSString *path in @[@"/Applications/Cydia.app", @"/Applications/Sileo.app", @"/bin/bash", @"/usr/sbin/sshd", @"/etc/apt", @"/private/var/lib/apt", @"/Library/MobileSubstrate"]) {
        if ([manager fileExistsAtPath:path]) {
            return YES;
        }
    }
    if ([UIApplication.sharedApplication canOpenURL:[NSURL URLWithString:@"cydia://"]]) {
        return YES;
    }
    return NO;
}

static NSString *HOLocalIP(void) {
    struct ifaddrs *interfaces = NULL;
    NSString *result = @"N/A";
    if (getifaddrs(&interfaces) == 0) {
        struct ifaddrs *cursor = interfaces;
        while (cursor) {
            if (cursor->ifa_addr->sa_family == AF_INET && (cursor->ifa_flags & IFF_RUNNING)) {
                NSString *name = [NSString stringWithUTF8String:cursor->ifa_name];
                if ([name isEqualToString:@"en0"] || [name isEqualToString:@"en1"]) {
                    char address[INET_ADDRSTRLEN] = {0};
                    inet_ntop(AF_INET, &((struct sockaddr_in *)cursor->ifa_addr)->sin_addr, address, sizeof(address));
                    result = [NSString stringWithUTF8String:address] ?: result;
                    break;
                }
            }
            cursor = cursor->ifa_next;
        }
        freeifaddrs(interfaces);
    }
    return result;
}

static NSString *HOMaskedStoredToken(void) {
    NSDictionary *values = NSUserDefaults.standardUserDefaults.dictionaryRepresentation;
    for (NSString *key in values) {
        NSString *lower = key.lowercaseString;
        if (!([lower containsString:@"token"] || [lower containsString:@"session"] || [lower containsString:@"auth"])) {
            continue;
        }
        id value = values[key];
        if ([value isKindOfClass:NSString.class] && ((NSString *)value).length > 0) {
            NSString *text = (NSString *)value;
            NSInteger visible = MIN(6, (NSInteger)text.length);
            return [NSString stringWithFormat:@"%@ = %@… (%lu chars)", key, [text substringToIndex:visible], (unsigned long)text.length];
        }
        return [NSString stringWithFormat:@"%@ = %@", key, value];
    }
    return @"Không lưu token trong UserDefaults";
}

static NSDictionary *HOFakeDeviceInfo(void) {
    return @{
        @"model": @"iPhone16,2",
        @"name": @"iPhone",
        @"systemVersion": @"18.5",
        @"identifierForVendor": HOFakeUUIDString(),
        @"uuid": HOFakeUUIDString(),
        @"stable_device_uuid": HOFakeUUIDString(),
        @"isPhysicalDevice": @YES
    };
}

static void HORemoveViewsInView(UIView *view) {
    for (UIView *subview in view.subviews.copy) {
        NSString *name = NSStringFromClass(subview.class);
        if ([name containsString:@"ScreenshotProtection"] || [name containsString:@"ScreenshotPrevent"] || [name containsString:@"ScreenProtect"]) {
            subview.hidden = YES;
            [subview removeFromSuperview];
        } else {
            HORemoveViewsInView(subview);
        }
    }
}

static void HORemoveProtectionViews(void) {
    for (UIWindow *window in UIApplication.sharedApplication.windows) {
        HORemoveViewsInView(window);
    }
}

static id HOUnboxed(id value) {
    return [value isKindOfClass:NSNull.class] ? nil : value;
}

static void HORemoveBlockObserversForNames(NSSet<NSString *> *names) {
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    for (NSMutableDictionary *record in hoBlockObservers.copy) {
        NSString *name = HOUnboxed(record[@"name"]);
        if (![names containsObject:name]) {
            continue;
        }
        id token = HOUnboxed(record[@"token"]);
        if (token) {
            [center removeObserver:token];
        }
        [hoBlockObservers removeObjectIdenticalTo:record];
    }
}

static void HORemoveTargetObserversForNames(NSSet<NSString *> *names) {
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    for (NSMutableDictionary *record in hoTargetObservers.copy) {
        NSString *name = HOUnboxed(record[@"name"]);
        if (![names containsObject:name]) {
            continue;
        }
        id target = [record[@"target"] nonretainedObjectValue];
        id object = HOUnboxed(record[@"object"]);
        if (target) {
            [center removeObserver:target name:name object:object];
        }
        [hoTargetObservers removeObjectIdenticalTo:record];
    }
}

static void HORemoveLogoutScriptHandlers(void) {
    if (!HOOrigRemoveScriptHandler) {
        return;
    }
    void (*original)(id, SEL, NSString *) = (void (*)(id, SEL, NSString *))HOOrigRemoveScriptHandler;
    SEL selector = @selector(removeScriptMessageHandlerForName:);
    for (WKUserContentController *controller in hoScriptControllers) {
        for (NSString *name in HOLogoutHandlerNames()) {
            original(controller, selector, name);
        }
    }
}

static void HOApplyToggle(HOToggle toggle, BOOL unblocked) {
    hoStates[toggle] = unblocked;
    if (unblocked && toggle == HOToggleScreenshot) {
        HORemoveProtectionViews();
        HORemoveBlockObserversForNames(HOScreenshotNotificationNames());
        HORemoveTargetObserversForNames(HOScreenshotNotificationNames());
    }
    if (unblocked && toggle == HOToggleRecord) {
        HORemoveBlockObserversForNames(HORecordNotificationNames());
        HORemoveTargetObserversForNames(HORecordNotificationNames());
    }
    if (unblocked && toggle == HOToggleLogout) {
        HORemoveLogoutScriptHandlers();
    }
    if (unblocked && toggle == HOToggleFocusBlur) {
        HORemoveBlockObserversForNames(HOLifecycleNotificationNames());
        HORemoveTargetObserversForNames(HOLifecycleNotificationNames());
    }
    if (unblocked && toggle == HOToggleClipboardLog) {
        [UIPasteboard generalPasteboard].string = @"";
    }
}

static void HOReplaceMethod(Class cls, SEL selector, const char *aliasName, id block, IMP *originalOut) {
    if (!cls || !selector || !block) {
        return;
    }
    Method method = class_getInstanceMethod(cls, selector);
    if (!method) {
        return;
    }
    NSValue *key = [NSValue valueWithPointer:method];
    if ([hoHookedMethods containsObject:key]) {
        return;
    }
    [hoHookedMethods addObject:key];
    const char *types = method_getTypeEncoding(method);
    IMP original = method_getImplementation(method);
    *originalOut = original;
    SEL alias = sel_registerName(aliasName);
    IMP replacement = imp_implementationWithBlock(block);
    if (!class_addMethod(cls, alias, replacement, types)) {
        Method aliasMethod = class_getInstanceMethod(cls, alias);
        if (aliasMethod) {
            method_setImplementation(aliasMethod, replacement);
        }
    }
    Method aliasMethod = class_getInstanceMethod(cls, alias);
    if (aliasMethod) {
        method_exchangeImplementations(method, aliasMethod);
    }
}

static void HOReplaceClassMethod(Class cls, SEL selector, const char *aliasName, id block, IMP *originalOut) {
    Class metaclass = object_getClass((id)cls);
    HOReplaceMethod(metaclass, selector, aliasName, block, originalOut);
}

static void HOHookNotificationCenter(void) {
    Class centerClass = NSNotificationCenter.class;

    HOReplaceMethod(centerClass, @selector(addObserverForName:object:queue:usingBlock:), "ho_addObserverForName:object:queue:usingBlock:", ^id(id self, NSString *name, id object, NSOperationQueue *queue, void (^notificationBlock)(NSNotification *)) {
        BOOL allowed = YES;
        if ([HOScreenshotNotificationNames() containsObject:name]) {
            allowed = !HOUnblocked(HOToggleScreenshot);
        } else if ([HORecordNotificationNames() containsObject:name]) {
            allowed = !HOUnblocked(HOToggleRecord);
        } else if ([HOLifecycleNotificationNames() containsObject:name]) {
            allowed = !(HOUnblocked(HOToggleLockWarning) || HOUnblocked(HOToggleFocusBlur));
        }
        if (!allowed) {
            return [NSObject new];
        }
        id (*original)(id, SEL, NSString *, id, NSOperationQueue *, void (^)(NSNotification *)) = (void *)HOOrigAddObserverBlock;
        SEL selector = @selector(addObserverForName:object:queue:usingBlock:);
        id token = original ? original(self, selector, name, object, queue, notificationBlock) : nil;
        id storedToken = token ?: [NSObject new];
        NSMutableDictionary *record = [NSMutableDictionary dictionary];
        record[@"token"] = storedToken;
        record[@"name"] = name ?: NSNull.null;
        [hoBlockObservers addObject:record];
        return storedToken;
    }, &HOOrigAddObserverBlock);

    HOReplaceMethod(centerClass, @selector(addObserver:selector:name:object:), "ho_addObserver:selector:name:object:", ^void(id self, id observer, SEL selector, NSString *name, id object) {
        BOOL allowed = YES;
        if ([HOScreenshotNotificationNames() containsObject:name]) {
            allowed = !HOUnblocked(HOToggleScreenshot);
        } else if ([HORecordNotificationNames() containsObject:name]) {
            allowed = !HOUnblocked(HOToggleRecord);
        } else if ([HOLifecycleNotificationNames() containsObject:name]) {
            allowed = !(HOUnblocked(HOToggleLockWarning) || HOUnblocked(HOToggleFocusBlur));
        }
        if (!allowed) {
            return;
        }
        void (*original)(id, SEL, id, SEL, NSString *, id) = (void *)HOOrigAddObserverTarget;
        if (original) {
            original(self, @selector(addObserver:selector:name:object:), observer, selector, name, object);
        }
        NSMutableDictionary *record = [NSMutableDictionary dictionary];
        record[@"target"] = [NSValue valueWithNonretainedObject:observer];
        record[@"selector"] = NSStringFromSelector(selector) ?: NSNull.null;
        record[@"name"] = name ?: NSNull.null;
        record[@"object"] = object ?: NSNull.null;
        [hoTargetObservers addObject:record];
    }, &HOOrigAddObserverTarget);
}

static void HOHookWebView(void) {
    HOReplaceMethod(WKUserContentController.class, @selector(addScriptMessageHandler:name:), "ho_addScriptMessageHandler:name:", ^void(WKUserContentController *self, id<WKScriptMessageHandler> handler, NSString *name) {
        [hoScriptControllers addObject:self];
        if ([name isEqualToString:@"fenix_solve"]) {
            void (*original)(id, SEL, id, NSString *) = (void *)HOOrigAddScriptHandler;
            if (original) {
                original(self, @selector(addScriptMessageHandler:name:), hoAIHandler, name);
            }
            return;
        }
        if (HOUnblocked(HOToggleLogout) && [HOLogoutHandlerNames() containsObject:name]) {
            return;
        }
        void (*original)(id, SEL, id, NSString *) = (void *)HOOrigAddScriptHandler;
        if (original) {
            original(self, @selector(addScriptMessageHandler:name:), handler, name);
        }
    }, &HOOrigAddScriptHandler);

    HOReplaceMethod(WKUserContentController.class, @selector(removeScriptMessageHandlerForName:), "ho_removeScriptMessageHandlerForName:", ^void(WKUserContentController *self, NSString *name) {
        [hoScriptControllers addObject:self];
        void (*original)(id, SEL, NSString *) = (void *)HOOrigRemoveScriptHandler;
        if (original) {
            original(self, @selector(removeScriptMessageHandlerForName:), name);
        }
    }, &HOOrigRemoveScriptHandler);

    HOReplaceMethod(WKWebView.class, @selector(evaluateJavaScript:completionHandler:), "ho_evaluateJavaScript:completionHandler:", ^void(WKWebView *self, NSString *script, void (^completion)(id, NSError *)) {
        hoLastWebView = self;
        BOOL blocked = NO;
        if (HOUnblocked(HOToggleSessionJS) && HOContainsMarker(script, HOBlockedJSMarkers())) {
            blocked = YES;
        }
        if (HOUnblocked(HOToggleOnlineStatus) && HOContainsMarker(script, HOOnlineJSMarkers())) {
            blocked = YES;
        }
        if (HOUnblocked(HOToggleFakeDevice) && HOContainsMarker(script, HOFakeDeviceJSMarkers())) {
            blocked = YES;
        }
        if (HOUnblocked(HOToggleClipboardLog) && HOContainsMarker(script, HOLogJSMarkers())) {
            blocked = YES;
        }
        if (blocked) {
            if (completion) {
                completion(nil, nil);
            }
            return;
        }
        void (*original)(id, SEL, NSString *, void (^)(id, NSError *)) = (void *)HOOrigEvaluateJS;
        if (original) {
            original(self, @selector(evaluateJavaScript:completionHandler:), script, completion);
        }
    }, &HOOrigEvaluateJS);
}

static void HOEnsureAIHandler(void) {
    if (!HOOrigAddScriptHandler || !hoAIHandler) {
        return;
    }
    void (*original)(id, SEL, id, NSString *) = (void *)HOOrigAddScriptHandler;
    SEL selector = @selector(addScriptMessageHandler:name:);
    for (WKUserContentController *controller in hoScriptControllers.copy) {
        if ([hoAIRegisteredControllers containsObject:controller]) {
            continue;
        }
        original(controller, selector, hoAIHandler, @"fenix_solve");
        [hoAIRegisteredControllers addObject:controller];
    }
}

static BOOL HOIsScreenshotMethod(NSString *method) {
    if ([method isEqualToString:@"preventScreenshotOn"] || [method isEqualToString:@"enablePreventScreenshot"] || [method isEqualToString:@"applyPreventScreenshotProtection"] || [method isEqualToString:@"configurePreventionScreenshot"]) {
        return YES;
    }
    if ([method hasPrefix:@"enableScreenshotBlocking"]) {
        return YES;
    }
    if ([method hasPrefix:@"protectDataLeakage"] && ![method hasSuffix:@"Off"]) {
        return YES;
    }
    return NO;
}

static BOOL HOIsRecordMethod(NSString *method) {
    return [method isEqualToString:@"preventScreenRecordOn"] || [method isEqualToString:@"enablePreventScreenRecording"];
}

static BOOL HOIsOnlineMethod(NSString *method) {
    NSString *lower = method.lowercaseString;
    return [lower containsString:@"online"] || [lower containsString:@"presence"] || [lower containsString:@"heartbeat"] || [lower containsString:@"keepalive"] || [lower containsString:@"activedevice"];
}

static BOOL HOIsDeviceMethod(NSString *method) {
    NSString *lower = method.lowercaseString;
    return [lower containsString:@"deviceinfo"] || [lower containsString:@"getiosinfo"] || [lower containsString:@"stable_device_uuid"] || [lower containsString:@"uuid"];
}

static void HOAnswer(id result, id value) {
    if (!result) {
        return;
    }
    void (^callback)(id) = (void (^)(id))result;
    callback(value);
}

static void HOHookPlugins(void) {
    NSArray<NSString *> *classNames = @[@"_TtC16screen_protector26SwiftScreenProtectorPlugin", @"SwiftScreenProtectorPlugin", @"ScreenProtectorPlugin"];
    for (NSString *className in classNames) {
        Class cls = NSClassFromString(className);
        if (!cls) {
            continue;
        }
        IMP capturedOriginal = NULL;
        HOReplaceMethod(cls, @selector(handleMethodCall:result:), "ho_handleMethodCall:result:", ^void(id self, id call, id result) {
            NSString *method = nil;
            @try {
                method = [call valueForKey:@"method"];
            } @catch (__unused NSException *exception) {
                method = nil;
            }
            if (HOUnblocked(HOToggleScreenshot) && HOIsScreenshotMethod(method)) {
                HOAnswer(result, @YES);
                return;
            }
            if ([method isEqualToString:@"isPreventScreenshotEnabled"] && HOUnblocked(HOToggleScreenshot)) {
                HOAnswer(result, @NO);
                return;
            }
            if (HOUnblocked(HOToggleRecord) && HOIsRecordMethod(method)) {
                HOAnswer(result, @YES);
                return;
            }
            if ([method isEqualToString:@"isPreventScreenRecordingEnabled"] && HOUnblocked(HOToggleRecord)) {
                HOAnswer(result, @NO);
                return;
            }
            IMP stored = (IMP)[hoPluginOriginals[className] pointerValue];
            void (*original)(id, SEL, id, id) = (void *)stored;
            if (original) {
                original(self, @selector(handleMethodCall:result:), call, result);
            }
        }, &capturedOriginal);
        if (capturedOriginal) {
            hoPluginOriginals[className] = [NSValue valueWithPointer:capturedOriginal];
        }
    }
}

static void HOHookMethodChannels(void) {
    Class cls = NSClassFromString(@"FlutterMethodChannel");
    if (!cls) {
        return;
    }
    HOReplaceMethod(cls, @selector(handleMethodCall:result:), "ho_channel_handleMethodCall:result:", ^void(id self, id call, id result) {
        NSString *method = nil;
        @try {
            method = [call valueForKey:@"method"];
        } @catch (__unused NSException *exception) {
            method = nil;
        }
        if (HOUnblocked(HOToggleOnlineStatus) && HOIsOnlineMethod(method)) {
            HOAnswer(result, @YES);
            return;
        }
        if (HOUnblocked(HOToggleFakeDevice) && HOIsDeviceMethod(method)) {
            HOAnswer(result, HOFakeDeviceInfo());
            return;
        }
        void (*original)(id, SEL, id, id) = (void *)HOOrigMethodChannel;
        if (original) {
            original(self, @selector(handleMethodCall:result:), call, result);
        }
    }, &HOOrigMethodChannel);
}

static void HOCollectQuestionSets(id object);

static void HOHookSystem(void) {
    HOReplaceClassMethod(NSJSONSerialization.class, @selector(JSONObjectWithData:options:error:), "ho_JSONObjectWithData:options:error:", ^id(id self, NSData *data, NSJSONReadingOptions options, NSError **error) {
        id (*original)(id, SEL, NSData *, NSJSONReadingOptions, NSError **) = (void *)HOOrigJSONObject;
        id object = original ? original(self, @selector(JSONObjectWithData:options:error:), data, options, error) : nil;
        if (object && hoQuestionQueue) {
            id captured = [object copy];
            dispatch_async(hoQuestionQueue, ^{
                HOCollectQuestionSets(captured);
            });
        }
        return object;
    }, &HOOrigJSONObject);

    HOReplaceMethod(NSFileManager.class, @selector(fileExistsAtPath:), "ho_fileExistsAtPath:", ^BOOL(id self, NSString *path) {
        if (HOUnblocked(HOToggleDetectHook) && HOIsJailbreakPath(path)) {
            return NO;
        }
        BOOL (*original)(id, SEL, NSString *) = (void *)HOOrigFileExists;
        return original ? original(self, @selector(fileExistsAtPath:), path) : NO;
    }, &HOOrigFileExists);

    HOReplaceMethod(UIPasteboard.class, @selector(string), "ho_pasteboardString", ^NSString *(id self) {
        if (HOUnblocked(HOToggleClipboardLog)) {
            return @"";
        }
        NSString *(*original)(id, SEL) = (void *)HOOrigPasteboardString;
        return original ? original(self, @selector(string)) : @"";
    }, &HOOrigPasteboardString);

    HOReplaceMethod(UIPasteboard.class, @selector(setString:), "ho_pasteboardSetString:", ^void(id self, NSString *value) {
        if (HOUnblocked(HOToggleClipboardLog)) {
            return;
        }
        void (*original)(id, SEL, NSString *) = (void *)HOOrigPasteboardSetString;
        if (original) {
            original(self, @selector(setString:), value);
        }
    }, &HOOrigPasteboardSetString);

    HOReplaceMethod(UIPasteboard.class, @selector(setData:forPasteboardType:), "ho_pasteboardSetData:forPasteboardType:", ^void(id self, NSData *data, NSString *type) {
        if (HOUnblocked(HOToggleClipboardLog)) {
            return;
        }
        void (*original)(id, SEL, NSData *, NSString *) = (void *)HOOrigPasteboardSetData;
        if (original) {
            original(self, @selector(setData:forPasteboardType:), data, type);
        }
    }, &HOOrigPasteboardSetData);

    Class deviceClass = UIDevice.class;
    HOReplaceMethod(deviceClass, @selector(model), "ho_deviceModel", ^NSString *(id self) {
        if (HOUnblocked(HOToggleFakeDevice)) {
            return @"iPhone16,2";
        }
        NSString *(*original)(id, SEL) = (void *)HOOrigUIDeviceModel;
        return original ? original(self, @selector(model)) : @"iPhone";
    }, &HOOrigUIDeviceModel);
    HOReplaceMethod(deviceClass, @selector(systemVersion), "ho_deviceVersion", ^NSString *(id self) {
        if (HOUnblocked(HOToggleFakeDevice)) {
            return @"18.5";
        }
        NSString *(*original)(id, SEL) = (void *)HOOrigUIDeviceVersion;
        return original ? original(self, @selector(systemVersion)) : @"";
    }, &HOOrigUIDeviceVersion);
    HOReplaceMethod(deviceClass, @selector(name), "ho_deviceName", ^NSString *(id self) {
        if (HOUnblocked(HOToggleFakeDevice)) {
            return @"iPhone";
        }
        NSString *(*original)(id, SEL) = (void *)HOOrigUIDeviceName;
        return original ? original(self, @selector(name)) : @"";
    }, &HOOrigUIDeviceName);
    HOReplaceMethod(deviceClass, @selector(identifierForVendor), "ho_deviceVUUID", ^NSUUID *(id self) {
        if (HOUnblocked(HOToggleFakeDevice)) {
            return [[NSUUID alloc] initWithUUIDString:HOFakeUUIDString()];
        }
        NSUUID *(*original)(id, SEL) = (void *)HOOrigUIDeviceVUUID;
        return original ? original(self, @selector(identifierForVendor)) : nil;
    }, &HOOrigUIDeviceVUUID);
}

static void HOHookLifecycleDelegates(void) {
    NSArray<NSDictionary *> *specs = @[
        @{@"class": @"_TtC6Runner11AppDelegate", @"selector": @"applicationWillResignActive:", @"alias": @"ho_applicationWillResignActive:"},
        @{@"class": @"_TtC6Runner11AppDelegate", @"selector": @"applicationDidEnterBackground:", @"alias": @"ho_applicationDidEnterBackground:"},
        @{@"class": @"_TtC6Runner13SceneDelegate", @"selector": @"sceneWillResignActive:", @"alias": @"ho_sceneWillResignActive:"},
        @{@"class": @"_TtC6Runner13SceneDelegate", @"selector": @"sceneDidEnterBackground:", @"alias": @"ho_sceneDidEnterBackground:"}
    ];
    for (NSDictionary *spec in specs) {
        Class cls = NSClassFromString(spec[@"class"]);
        if (!cls) {
            continue;
        }
        NSString *selectorName = spec[@"selector"];
        NSString *key = [NSString stringWithFormat:@"%@|%@", spec[@"class"], selectorName];
        SEL selector = NSSelectorFromString(selectorName);
        IMP capturedOriginal = NULL;
        HOReplaceMethod(cls, selector, [spec[@"alias"] UTF8String], ^void(id self, id argument) {
            if (HOUnblocked(HOToggleLockWarning) || HOUnblocked(HOToggleFocusBlur)) {
                return;
            }
            IMP stored = (IMP)[hoLifecycleOriginals[key] pointerValue];
            void (*original)(id, SEL, id) = (void *)stored;
            if (original) {
                original(self, NSSelectorFromString(selectorName), argument);
            }
        }, &capturedOriginal);
        if (capturedOriginal) {
            hoLifecycleOriginals[key] = [NSValue valueWithPointer:capturedOriginal];
        }
    }
}

static BOOL HOLooksLikeLockWarning(UIViewController *viewController) {
    if (![viewController isKindOfClass:UIAlertController.class]) {
        return NO;
    }
    UIAlertController *alert = (UIAlertController *)viewController;
    NSString *text = [NSString stringWithFormat:@"%@ %@", alert.title ?: @"", alert.message ?: @""].lowercaseString;
    NSArray<NSString *> *markers = @[@"lockwarning", @"warning", @"cảnh báo", @"canh bao", @"khoá", @"khóa", @"vi phạm", @"vi pham", @"rời bài", @"roi bai"];
    for (NSString *marker in markers) {
        if ([text containsString:marker]) {
            return YES;
        }
    }
    return NO;
}

static void HOHookAlerts(void) {
    HOReplaceMethod(UIViewController.class, @selector(presentViewController:animated:completion:), "ho_presentViewController:animated:completion:", ^void(UIViewController *self, UIViewController *viewController, BOOL animated, void (^completion)(void)) {
        if ((HOUnblocked(HOToggleLockWarning) || HOUnblocked(HOToggleFocusBlur)) && HOLooksLikeLockWarning(viewController)) {
            if (completion) {
                completion();
            }
            return;
        }
        void (*original)(id, SEL, UIViewController *, BOOL, void (^)(void)) = (void *)HOOrigPresentVC;
        if (original) {
            original(self, @selector(presentViewController:animated:completion:), viewController, animated, completion);
        }
    }, &HOOrigPresentVC);
}

@interface HOGestureTarget : NSObject <UIGestureRecognizerDelegate>
@end

@implementation HOGestureTarget

- (void)handleTap:(UITapGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateEnded || gesture.view != [HOMenu appWindow]) {
        return;
    }
    NSTimeInterval now = NSDate.date.timeIntervalSince1970;
    if (hoLastTapTime > 0 && now - hoLastTapTime <= 1.0) {
        hoLastTapTime = 0;
        [HOMenu show];
        return;
    }
    hoLastTapTime = now;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    return YES;
}

@end

@interface HOSwitch : UISwitch
@property (nonatomic) NSInteger hoIndex;
@end

@implementation HOSwitch
@end

@interface HOTile : UIButton
@property (nonatomic) NSInteger hoIndex;
@end

@implementation HOTile
@end

static NSString *HOStringValue(id value) {
    if ([value isKindOfClass:NSString.class]) {
        return value;
    }
    if ([value isKindOfClass:NSNumber.class]) {
        return ((NSNumber *)value).stringValue;
    }
    return @"";
}

static NSString *HOFirstValue(NSDictionary *dictionary, NSArray<NSString *> *keys) {
    for (NSString *key in keys) {
        id value = dictionary[key];
        NSString *text = HOStringValue(value);
        if (text.length > 0) {
            return text;
        }
    }
    return @"";
}

static void HOCollectQuestionSetsDepth(id object, NSInteger depth) {
    if (depth > 6 || !object) {
        return;
    }
    if ([object isKindOfClass:NSArray.class]) {
        for (id item in (NSArray *)object) {
            HOCollectQuestionSetsDepth(item, depth + 1);
        }
        return;
    }
    if (![object isKindOfClass:NSDictionary.class]) {
        return;
    }
    NSDictionary *dictionary = (NSDictionary *)object;
    for (NSString *key in dictionary) {
        NSString *lower = key.lowercaseString;
        BOOL listKey = [lower containsString:@"de_thi"] || [lower containsString:@"quiz"] || [lower containsString:@"bai_tap"] || [lower containsString:@"exam"] || [lower containsString:@"question"];
        id value = dictionary[key];
        if (listKey && [value isKindOfClass:NSArray.class]) {
            for (id item in (NSArray *)value) {
                if (![item isKindOfClass:NSDictionary.class]) {
                    continue;
                }
                NSDictionary *entry = (NSDictionary *)item;
                NSString *title = HOFirstValue(entry, @[@"ten_de_thi", @"ten_bai_tap", @"ten_quiz", @"title", @"name", @"de_thi_mo_ta"]);
                NSString *identifier = HOFirstValue(entry, @[@"id_de_thi", @"id_quiz", @"id_bai_tap", @"id", @"examId", @"quizId"]);
                NSString *url = HOFirstValue(entry, @[@"url", @"link", @"route", @"href"]);
                if (title.length == 0 && identifier.length == 0) {
                    continue;
                }
                if (title.length == 0) {
                    title = [NSString stringWithFormat:@"Bài %@", identifier];
                }
                BOOL duplicate = NO;
                for (NSDictionary *existing in hoQuestionSets) {
                    if ([HOStringValue(existing[@"id"]) isEqualToString:identifier] && [HOStringValue(existing[@"title"]) isEqualToString:title]) {
                        duplicate = YES;
                        break;
                    }
                }
                if (!duplicate && hoQuestionSets.count < 60) {
                    [hoQuestionSets addObject:@{@"title": title, @"id": identifier, @"url": url}];
                }
            }
        }
        HOCollectQuestionSetsDepth(value, depth + 1);
    }
}

static void HOCollectQuestionSets(id object) {
    if (!hoQuestionSets) {
        hoQuestionSets = [NSMutableArray array];
    }
    HOCollectQuestionSetsDepth(object, 0);
}

static NSString *HOEscapeJS(NSString *text) {
    NSString *escaped = [text stringByReplacingOccurrencesOfString:@"\\" withString:@"\\\\"];
    escaped = [escaped stringByReplacingOccurrencesOfString:@"'" withString:@"\\'"];
    escaped = [escaped stringByReplacingOccurrencesOfString:@"\n" withString:@"\\n"];
    escaped = [escaped stringByReplacingOccurrencesOfString:@"\r" withString:@"\\r"];
    return escaped;
}

static WKWebView *HOFindWebViewInView(UIView *view) {
    if ([view isKindOfClass:WKWebView.class]) {
        return (WKWebView *)view;
    }
    for (UIView *subview in view.subviews.copy) {
        WKWebView *found = HOFindWebViewInView(subview);
        if (found) {
            return found;
        }
    }
    return nil;
}

static WKWebView *HOCurrentWebView(void) {
    if (hoLastWebView && hoLastWebView.superview) {
        return hoLastWebView;
    }
    UIWindow *window = [HOMenu appWindow];
    return window ? HOFindWebViewInView(window) : nil;
}

static void HOEvaluateOriginal(WKWebView *webView, NSString *script, void (^completion)(id, NSError *)) {
    if (!webView || !HOOrigEvaluateJS) {
        if (completion) {
            completion(nil, nil);
        }
        return;
    }
    void (*original)(id, SEL, NSString *, void (^)(id, NSError *)) = (void *)HOOrigEvaluateJS;
    original(webView, @selector(evaluateJavaScript:completionHandler:), script, completion);
}

static void HOFillAnswerInWebView(NSString *answerText) {
    NSString *answer = [answerText copy];
    dispatch_async(dispatch_get_main_queue(), ^{
        WKWebView *webView = HOCurrentWebView();
        if (!webView || answer.length == 0 || !HOUnblocked(HOToggleAutoFill)) {
            return;
        }
        NSString *escaped = HOEscapeJS(answer);
    NSString *script = [NSString stringWithFormat:@"(function(){var raw='%@';var autoClick=%@;var norm=function(s){return (s||'').normalize('NFD').replace(/[\\u0300-\\u036f]/g,'').toLowerCase().replace(/[^a-z0-9]+/g,' ').trim();};var nraw=norm(raw);var letter='';var marker=nraw.match(/(?:dap an|answer|chon|ket qua|dung)[^a-z0-9]{0,12}([a-e])\\b/);if(marker)letter=marker[1].toUpperCase();if(!letter){var plain=nraw.match(/\\b([a-e])\\s*[.):\\-]/);if(plain)letter=plain[1].toUpperCase();}var idx=nraw.search(/(?:dap an|answer|chon|ket qua)/);var keys=nraw.slice(idx>=0?idx:0).split(' ').filter(function(w){return w.length>3&&({'dap':1,'an':1,'answer':1,'chon':1,'ket':1,'qua':1,'dung':1,'correct':1})[w]!==1;});var candidates=Array.prototype.slice.call(document.querySelectorAll('input[type=radio],input[type=checkbox],[role=radio],[data-option],[data-answer],.option,.answer,.choice,.cau-tra-loi,.dap-an,.select-item,label'));candidates=candidates.filter(function(el){return el.id!=='fenix_solve_btn'&&!el.closest('button,a,[type=submit],[type=button]');});var target=null;function letterOf(el){var text=[el.getAttribute('data-option'),el.getAttribute('data-answer'),el.getAttribute('value'),el.textContent].join(' ');var n=norm(text);return (n.match(/\\b([a-e])\\b/)||[])[1]||'';}if(letter){for(var i=0;i<candidates.length;i++){if(letterOf(candidates[i]).toLowerCase()===letter.toLowerCase()){target=candidates[i];break;}}}if(!target&&letter){var pos=letter.charCodeAt(0)-65;if(pos>=0&&pos<candidates.length)target=candidates[pos];}if(!target&&keys.length){var best=0;for(var j=0;j<candidates.length;j++){var n=norm(candidates[j].textContent);var score=0;for(var k=0;k<keys.length;k++){if(n.indexOf(keys[k])>=0)score++;}if(score>best){best=score;target=candidates[j];}}}if(!target)return 'none';var input=null;if(target.tagName==='INPUT'&&(target.type==='radio'||target.type==='checkbox'))input=target;else input=target.querySelector('input[type=radio],input[type=checkbox]');if(input){input.checked=true;var changeEvent=document.createEvent('HTMLEvents');changeEvent.initEvent('input',true,true);input.dispatchEvent(changeEvent);var changeEvent2=document.createEvent('HTMLEvents');changeEvent2.initEvent('change',true,true);input.dispatchEvent(changeEvent2);}else if(autoClick){var clickEvent=document.createEvent('MouseEvents');clickEvent.initMouseEvent('click',true,true,window,0,0,0,0,0,false,false,false,false,0,null);target.dispatchEvent(clickEvent);}return input?'input':'click';})()", escaped, HOUnblocked(HOToggleAutoSelect) ? @"true" : @"false"];
        HOEvaluateOriginal(webView, script, nil);
    });
}

static void HOInjectSolveButton(void) {
    WKWebView *webView = HOCurrentWebView();
    if (!webView) {
        return;
    }
    NSString *script = @"(function(){var id='fenix_solve_btn';if(document.getElementById(id))return;var b=document.createElement('button');b.id=id;b.textContent='Giải';b.style.position='fixed';b.style.zIndex='999999';b.style.right='14px';b.style.bottom='118px';b.style.padding='9px 15px';b.style.borderRadius='18px';b.style.background='linear-gradient(135deg,#22d3ee,#a855f7)';b.style.color='#fff';b.style.font='600 14px -apple-system';b.style.boxShadow='0 6px 18px rgba(0,0,0,.35)';b.onclick=function(){window.webkit.messageHandlers.fenix_solve.postMessage('solve');};document.body.appendChild(b);})()";
    HOEvaluateOriginal(webView, script, nil);
}

static void HORemoveSolveButton(void) {
    WKWebView *webView = HOCurrentWebView();
    if (!webView) {
        return;
    }
    NSString *script = @"(function(){var b=document.getElementById('fenix_solve_btn');if(b)b.remove();})()";
    HOEvaluateOriginal(webView, script, nil);
    hoSolveButtonInjected = NO;
}

static void HOPresentAIResult(NSString *text) {
    dispatch_async(dispatch_get_main_queue(), ^{
        hoAIResult = text ?: @"";
        UIViewController *controller = [HOMenu topViewController];
        if (!controller) {
            return;
        }
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"FENIXCHEAT AI" message:hoAIResult preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:HOLocalized(@"Copy", @"Copy", @"复制") style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [HOMenu copyAIResult];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:HOLocalized(@"Đóng", @"Close", @"关闭") style:UIAlertActionStyleCancel handler:nil]];
        [controller presentViewController:alert animated:YES completion:nil];
    });
}

static NSString *HOAIAnswerFromJSON(NSData *data) {
    if (!data) {
        return @"";
    }
    NSError *error = nil;
    id object = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&error];
    if ([object isKindOfClass:NSDictionary.class]) {
        NSDictionary *dictionary = (NSDictionary *)object;
        NSArray *choices = dictionary[@"choices"];
        if ([choices isKindOfClass:NSArray.class] && choices.count > 0 && [choices[0] isKindOfClass:NSDictionary.class]) {
            NSDictionary *choice = choices[0];
            NSDictionary *message = choice[@"message"];
            if ([message isKindOfClass:NSDictionary.class]) {
                NSString *content = HOStringValue(message[@"content"]);
                if (content.length > 0) {
                    return content;
                }
            }
            NSString *text = HOStringValue(choice[@"text"]);
            if (text.length > 0) {
                return text;
            }
        }
        NSString *answer = HOFirstValue(dictionary, @[@"answer", @"response", @"content", @"message"]);
        if (answer.length > 0) {
            return answer;
        }
    }
    NSString *raw = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    return raw.length > 4000 ? [raw substringToIndex:4000] : (raw ?: @"");
}

static NSString *HOAIAnswerFromProviderJSON(NSData *data, HOAIProvider provider) {
    NSError *error = nil;
    NSDictionary *root = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:&error] : nil;
    if ([root isKindOfClass:NSDictionary.class]) {
        if (provider == HOAIProviderGemini) {
            NSArray *candidates = root[@"candidates"];
            if ([candidates isKindOfClass:NSArray.class]) {
                for (id candidateValue in candidates) {
                    if (![candidateValue isKindOfClass:NSDictionary.class]) {
                        continue;
                    }
                    NSDictionary *content = candidateValue[@"content"];
                    NSArray *parts = [content isKindOfClass:NSDictionary.class] ? content[@"parts"] : nil;
                    if (![parts isKindOfClass:NSArray.class]) {
                        continue;
                    }
                    for (id partValue in parts) {
                        if (![partValue isKindOfClass:NSDictionary.class]) {
                            continue;
                        }
                        NSString *text = HOStringValue(partValue[@"text"]);
                        if (text.length > 0) {
                            return text;
                        }
                    }
                }
            }
        }
        if (provider == HOAIProviderAnthropic) {
            NSArray *content = root[@"content"];
            if ([content isKindOfClass:NSArray.class]) {
                for (id itemValue in content) {
                    if (![itemValue isKindOfClass:NSDictionary.class]) {
                        continue;
                    }
                    NSString *text = HOStringValue(itemValue[@"text"]);
                    if (text.length > 0) {
                        return text;
                    }
                }
            }
        }
    }
    return HOAIAnswerFromJSON(data);
}

static void HOCallAI(NSString *question) {
    if (hoAIbusy) {
        HOPresentAIResult(HOLocalized(@"AI đang xử lý câu trước.", @"AI is still processing.", @"AI 正在处理上一题。"));
        return;
    }
    if (hoAIKey.length == 0) {
        HOPresentAIResult(HOLocalized5(@"Vào Cài đặt → API → nhập API key.", @"Open Settings → API → enter API key.", @"请在设置 → API 输入密钥。", @"Réglages → API → saisir la clé.", @"Ajustes → API → ingresar clave."));
        return;
    }
    HOAIProvider provider = HOAIProviderForKey(hoAIKey);
    hoAIEndpoint = HOAIEndpointForProvider(provider);
    hoAIModel = HOAIModelForProvider(provider);
    NSURL *url = [NSURL URLWithString:hoAIEndpoint];
    if (!url) {
        HOPresentAIResult(HOLocalized(@"API endpoint không hợp lệ.", @"Invalid API endpoint.", @"API 地址无效。"));
        return;
    }
    hoAIbusy = YES;
    NSString *prompt = [NSString stringWithFormat:@"%@\n\n%@", HOLocalized(@"Giải câu hỏi trắc nghiệm sau bằng tiếng Việt. Trả lời đáp án đúng và giải thích ngắn gọn.", @"Solve the multiple-choice question in Vietnamese. Give the correct answer and a short explanation.", @"请解答以下选择题，用中文给出正确答案和简短解释。"), question];
    NSDictionary *body;
    if (provider == HOAIProviderGemini) {
        body = @{@"contents": @[@{@"parts": @[@{@"text": prompt}]}]};
    } else if (provider == HOAIProviderAnthropic) {
        body = @{@"model": hoAIModel, @"max_tokens": @1024, @"messages": @[@{@"role": @"user", @"content": prompt}]};
    } else {
        body = @{
            @"model": hoAIModel,
            @"messages": @[@{@"role": @"system", @"content": @"You are a precise exam solver."}, @{@"role": @"user", @"content": prompt}],
            @"temperature": @0.2
        };
    }
    NSError *jsonError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:body options:0 error:&jsonError];
    if (!jsonData) {
        hoAIbusy = NO;
        HOPresentAIResult(jsonError.localizedDescription ?: @"JSON error");
        return;
    }
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = @"POST";
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    if (provider == HOAIProviderGemini) {
        [request setValue:hoAIKey forHTTPHeaderField:@"x-goog-api-key"];
    } else if (provider == HOAIProviderAnthropic) {
        [request setValue:hoAIKey forHTTPHeaderField:@"x-api-key"];
        [request setValue:@"2023-06-01" forHTTPHeaderField:@"anthropic-version"];
    } else {
        [request setValue:[NSString stringWithFormat:@"Bearer %@", hoAIKey] forHTTPHeaderField:@"Authorization"];
    }
    request.HTTPBody = jsonData;
    request.timeoutInterval = 30;
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data, __unused NSURLResponse *response, NSError *error) {
        hoAIbusy = NO;
        if (error) {
            HOPresentAIResult(error.localizedDescription);
            return;
        }
        NSString *answer = HOAIAnswerFromProviderJSON(data, provider);
        if (answer.length > 0) {
            HOFillAnswerInWebView(answer);
        }
        HOPresentAIResult(answer.length > 0 ? answer : HOLocalized(@"AI không trả về nội dung.", @"AI returned no content.", @"AI 未返回内容。"));
    }];
    [task resume];
}

static void HOFetchQuestionAndSolve(void) {
    WKWebView *webView = HOCurrentWebView();
    if (!webView) {
        HOPresentAIResult(HOLocalized(@"Không tìm thấy WebView bài học.", @"Question WebView not found.", @"未找到题目 WebView。"));
        return;
    }
    NSString *script = @"(function(){var sels=['.question-text','.cau-hoi','.question','.content','#question','article','main'];var el=document.body;for(var i=0;i<sels.length;i++){var x=document.querySelector(sels[i]);if(x&&x.innerText&&x.innerText.trim().length>10){el=x;break;}}return el?el.innerText.slice(0,4000):'';})()";
    HOEvaluateOriginal(webView, script, ^(id result, __unused NSError *error) {
        NSString *question = [result isKindOfClass:NSString.class] ? result : @"";
        question = [question stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        if (question.length == 0) {
            question = HOLocalized(@"Không đọc được câu hỏi từ DOM. Hãy bấm lại khi câu hỏi đã hiển thị.", @"Could not read DOM question. Tap again when the question is visible.", @"无法读取题目，请题目显示后重试。");
        }
        HOCallAI(question);
    });
}

static void HOOpenQuestionSet(NSDictionary *entry) {
    WKWebView *webView = HOCurrentWebView();
    if (!webView) {
        return;
    }
    NSString *identifier = HOEscapeJS(HOStringValue(entry[@"id"]));
    NSString *url = HOEscapeJS(HOStringValue(entry[@"url"]));
    NSString *script = [NSString stringWithFormat:@"(function(){var id='%@';try{if(window.flutter_inappwebview&&window.flutter_inappwebview.callHandler){window.flutter_inappwebview.callHandler('bat_dau_thi',id);window.flutter_inappwebview.callHandler('startExam',id);}}catch(e){}if('%@'.length>0){window.location.href='%@';}})()", identifier, url, url];
    HOEvaluateOriginal(webView, script, nil);
}

@interface HOAIHandler : NSObject <WKScriptMessageHandler>
@end

@implementation HOAIHandler
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    if ([message.name isEqualToString:@"fenix_solve"]) {
        [HOMenu solveQuestion];
    }
}
@end

@implementation HOMenu

+ (UIWindow *)keyWindow {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class] || scene.activationState != UISceneActivationStateForegroundActive) {
            continue;
        }
        for (UIWindow *window in ((UIWindowScene *)scene).windows) {
            if (window.isKeyWindow) {
                return window;
            }
        }
    }
    return UIApplication.sharedApplication.keyWindow;
}

+ (UIWindow *)appWindow {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class] || scene.activationState != UISceneActivationStateForegroundActive) {
            continue;
        }
        for (UIWindow *window in ((UIWindowScene *)scene).windows) {
            if (window == hoMenuWindow || window.tag == HO_MENU_TAG || !window.rootViewController) {
                continue;
            }
            return window;
        }
    }
    for (UIWindow *window in UIApplication.sharedApplication.windows) {
        if (window != hoMenuWindow && window.tag != HO_MENU_TAG && window.rootViewController) {
            return window;
        }
    }
    return nil;
}

+ (void)installGesture {
    UIWindow *window = [self appWindow];
    if (!window || !hoGesture) {
        return;
    }
    for (UIWindow *existing in UIApplication.sharedApplication.windows.copy) {
        if (existing != window && [existing.gestureRecognizers containsObject:hoGesture]) {
            [existing removeGestureRecognizer:hoGesture];
        }
    }
    if (![window.gestureRecognizers containsObject:hoGesture]) {
        [window addGestureRecognizer:hoGesture];
    }
}

+ (UIViewController *)topViewController {
    UIViewController *controller = [self appWindow].rootViewController;
    while (controller.presentedViewController) {
        controller = controller.presentedViewController;
    }
    if ([controller isKindOfClass:UINavigationController.class]) {
        controller = ((UINavigationController *)controller).visibleViewController ?: controller;
    }
    if ([controller isKindOfClass:UITabBarController.class]) {
        controller = ((UITabBarController *)controller).selectedViewController ?: controller;
    }
    return controller;
}

+ (CGPoint)baseMenuCenter {
    CGSize screen = HOGeometryBounds();
    return CGPointMake(screen.width / 2, screen.height / 2);
}

+ (CGPoint)menuCenter {
    CGPoint base = [self baseMenuCenter];
    return CGPointMake(base.x + hoMenuOffset.x, base.y + hoMenuOffset.y);
}

+ (CGPoint)floatingIconCenter {
    if (hoIconCenter.x == 0.0 && hoIconCenter.y == 0.0) {
        CGSize screen = HOGeometryBounds();
        hoIconCenter = CGPointMake(screen.width - HO_ICON_SIZE, 140.0);
    }
    return hoIconCenter;
}

+ (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIView *panel = gesture.view;
    if (!panel || !panel.superview) {
        return;
    }
    if (gesture.state == UIGestureRecognizerStateBegan) {
        hoPanStartCenter = panel.center;
    }
    CGPoint translation = [gesture translationInView:panel.superview];
    CGPoint next = CGPointMake(hoPanStartCenter.x + translation.x, hoPanStartCenter.y + translation.y);
    CGSize screen = panel.superview ? panel.superview.bounds.size : HOGeometryBounds();
    CGFloat halfWidth = panel.frame.size.width / 2;
    CGFloat halfHeight = panel.frame.size.height / 2;
    next.x = MIN(MAX(next.x, halfWidth + 6), screen.width - halfWidth - 6);
    next.y = MIN(MAX(next.y, halfHeight + 6), screen.height - halfHeight - 6);
    panel.center = next;
    if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled) {
        CGPoint base = [self baseMenuCenter];
        hoMenuOffset = CGPointMake(next.x - base.x, next.y - base.y);
    }
}

+ (void)handlePinch:(UIPinchGestureRecognizer *)gesture {
    UIView *panel = gesture.view;
    if (!panel) {
        return;
    }
    if (gesture.state == UIGestureRecognizerStateBegan) {
        hoPinchStartScale = hoMenuScale;
    }
    CGFloat scale = hoPinchStartScale * gesture.scale;
    hoMenuScale = MIN(MAX(scale, HO_MIN_SCALE), 1.0);
    panel.transform = CGAffineTransformMakeScale(hoMenuScale, hoMenuScale);
    if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled) {
        hoPinchStartScale = hoMenuScale;
    }
}

+ (void)handleIconPan:(UIPanGestureRecognizer *)gesture {
    UIView *icon = gesture.view;
    if (!icon) {
        return;
    }
    if (gesture.state == UIGestureRecognizerStateBegan) {
        hoIconPanStart = icon.center;
        hoIconDidPan = NO;
    }
    if (gesture.state == UIGestureRecognizerStateChanged) {
        hoIconDidPan = YES;
    }
    CGPoint translation = [gesture translationInView:icon.superview];
    CGPoint next = CGPointMake(hoIconPanStart.x + translation.x, hoIconPanStart.y + translation.y);
    CGSize screen = icon.superview ? icon.superview.bounds.size : HOGeometryBounds();
    CGFloat half = HO_ICON_SIZE / 2 + 6;
    next.x = MIN(MAX(next.x, half), screen.width - half);
    next.y = MIN(MAX(next.y, half), screen.height - half);
    icon.center = next;
    if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled) {
        hoIconCenter = next;
        if (hoIconDidPan) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                hoIconDidPan = NO;
            });
        }
    }
}

+ (void)loadIconImageForButton:(UIButton *)button {
    NSURL *url = [NSURL URLWithString:HOIconImageURL];
    if (!url) {
        return;
    }
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, __unused NSURLResponse *response, __unused NSError *error) {
        UIImage *image = [UIImage imageWithData:data];
        if (!image) {
            return;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [button setImage:image forState:UIControlStateNormal];
            [button setTitle:nil forState:UIControlStateNormal];
            button.imageView.contentMode = UIViewContentModeScaleAspectFill;
            button.imageView.clipsToBounds = YES;
        });
    }];
    [task resume];
}

+ (UIButton *)floatingIcon {
    for (UIView *view in hoMenuWindow.subviews.copy) {
        if (view.tag == HO_ICON_TAG && [view isKindOfClass:UIButton.class]) {
            return (UIButton *)view;
        }
    }
    UIButton *icon = [UIButton buttonWithType:UIButtonTypeCustom];
    icon.tag = HO_ICON_TAG;
    icon.frame = CGRectMake(0, 0, HO_ICON_SIZE, HO_ICON_SIZE);
    icon.center = [self floatingIconCenter];
    icon.layer.cornerRadius = HO_ICON_SIZE / 2;
    icon.layer.borderWidth = 1.0;
    icon.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.42].CGColor;
    icon.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.82];
    icon.clipsToBounds = YES;
    icon.imageView.contentMode = UIViewContentModeScaleAspectFill;
    icon.imageView.clipsToBounds = YES;
    icon.accessibilityLabel = @"FENIXCHEAT";
    [icon setTitle:@"F" forState:UIControlStateNormal];
    [icon setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [icon addTarget:self action:@selector(restore) forControlEvents:UIControlEventTouchUpInside];
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleIconPan:)];
    pan.cancelsTouchesInView = YES;
    [icon addGestureRecognizer:pan];
    [self loadIconImageForButton:icon];
    return icon;
}

+ (void)redraw {
    if (!hoMenuWindow) {
        return;
    }
    for (UIView *view in hoMenuWindow.subviews.copy) {
        [view removeFromSuperview];
    }
    UIView *panel = [self buildPanel];
    panel.center = [self menuCenter];
    panel.alpha = 1.0;
    panel.transform = CGAffineTransformMakeScale(hoMenuScale, hoMenuScale);
    [hoMenuWindow addSubview:panel];
    hoIconVisible = NO;
}

+ (void)redrawIfVisible {
    if (hoMenuWindow && !hoMenuWindow.hidden && !hoIconVisible) {
        [self redraw];
    }
}

+ (void)show {
    if (hoIconVisible) {
        [self restore];
        return;
    }
    if (!hoMenuWindow) {
        CGSize bounds = HOGeometryBounds();
        hoMenuWindow = [[HOOverlayWindow alloc] initWithFrame:CGRectMake(0.0, 0.0, bounds.width, bounds.height)];
        hoMenuWindow.windowLevel = UIWindowLevelAlert + 100;
        hoMenuWindow.backgroundColor = UIColor.clearColor;
        hoMenuWindow.tag = HO_MENU_TAG;
        hoMenuWindow.hidden = YES;
    }
    for (UIWindow *window in UIApplication.sharedApplication.windows.copy) {
        if (window != hoMenuWindow && window.tag == HO_MENU_TAG) {
            window.hidden = YES;
        }
    }
    [self redraw];
    UIView *panel = [self menuPanel];
    panel.alpha = 0.0;
    panel.transform = CGAffineTransformMakeScale(hoMenuScale * 0.96, hoMenuScale * 0.96);
    hoMenuWindow.hidden = NO;
    hoMenuWindow.alpha = 1.0;
    [UIView animateWithDuration:0.18 delay:0 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
        panel.alpha = 1.0;
        panel.transform = CGAffineTransformMakeScale(hoMenuScale, hoMenuScale);
    } completion:nil];
}

+ (void)hide {
    hoIconVisible = NO;
    hoCaptureHidden = NO;
    if (!hoMenuWindow) {
        return;
    }
    hoMenuWindow.hidden = YES;
    for (UIView *view in hoMenuWindow.subviews.copy) {
        [view removeFromSuperview];
    }
}

+ (UIColor *)textColor {
    return hoTheme == 0 ? [UIColor colorWithRed:243.0 / 255.0 green:243.0 / 255.0 blue:245.0 / 255.0 alpha:1.0] : [UIColor colorWithWhite:0.08 alpha:1.0];
}

+ (UIColor *)accentTextColor {
    return HOAccentTextColor();
}

+ (void)applyOpacity {
    UIView *panel = [self menuPanel];
    if (!panel || ![panel isKindOfClass:UIVisualEffectView.class]) {
        return;
    }
    UIColor *background = hoTheme == 0 ? [UIColor colorWithRed:8.0 / 255.0 green:9.0 / 255.0 blue:18.0 / 255.0 alpha:0.96 * hoMenuAlpha] : [UIColor colorWithWhite:1.0 alpha:0.96 * hoMenuAlpha];
    UIColor *sidebarColor = hoTheme == 0 ? [UIColor colorWithRed:10.0 / 255.0 green:11.0 / 255.0 blue:21.0 / 255.0 alpha:hoMenuAlpha] : [UIColor colorWithWhite:1.0 alpha:hoMenuAlpha];
    UIColor *card = hoTheme == 0 ? [UIColor colorWithRed:26.0 / 255.0 green:29.0 / 255.0 blue:41.0 / 255.0 alpha:hoMenuAlpha] : [UIColor colorWithWhite:1.0 alpha:hoMenuAlpha];
    UIView *contentView = ((UIVisualEffectView *)panel).contentView;
    NSMutableArray<UIView *> *queue = [NSMutableArray arrayWithArray:contentView.subviews];
    while (queue.count > 0) {
        UIView *view = queue.firstObject;
        [queue removeObjectAtIndex:0];
        if (view.tag == HO_OPACITY_BG_TAG) {
            view.backgroundColor = background;
        } else if (view.tag == HO_OPACITY_SIDEBAR_TAG) {
            view.backgroundColor = sidebarColor;
        } else if (view.tag == HO_OPACITY_CARD_TAG) {
            view.backgroundColor = card;
        }
        [queue addObjectsFromArray:view.subviews];
    }
}

+ (UILabel *)labelWithText:(NSString *)text frame:(CGRect)frame fontSize:(CGFloat)size bold:(BOOL)bold {
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.text = text;
    label.font = bold ? [UIFont boldSystemFontOfSize:size] : [UIFont systemFontOfSize:size];
    label.textColor = [self textColor];
    label.backgroundColor = UIColor.clearColor;
    label.numberOfLines = 2;
    return label;
}

+ (UIButton *)buttonWithTitle:(NSString *)title frame:(CGRect)frame action:(SEL)action target:(id)target {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.frame = frame;
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:[self textColor] forState:UIControlStateNormal];
    button.backgroundColor = hoTheme == 0 ? [UIColor colorWithWhite:1.0 alpha:0.14] : [UIColor colorWithWhite:0.0 alpha:0.09];
    button.layer.cornerRadius = 10;
    [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

+ (UITextField *)textFieldWithPlaceholder:(NSString *)placeholder frame:(CGRect)frame tag:(NSInteger)tag secure:(BOOL)secure {
    UITextField *field = [[UITextField alloc] initWithFrame:frame];
    field.tag = tag;
    field.placeholder = placeholder;
    field.secureTextEntry = secure;
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.spellCheckingType = UITextSpellCheckingTypeNo;
    field.textColor = [self textColor];
    field.font = [UIFont systemFontOfSize:12];
    field.borderStyle = UITextBorderStyleRoundedRect;
    field.backgroundColor = hoTheme == 0 ? [UIColor colorWithWhite:1.0 alpha:0.10] : [UIColor colorWithWhite:1.0 alpha:0.65];
    field.returnKeyType = UIReturnKeyDone;
    [field addTarget:self action:@selector(configChanged:) forControlEvents:UIControlEventEditingDidEnd];
    return field;
}

+ (HOTile *)tileWithTitle:(NSString *)title index:(NSInteger)index frame:(CGRect)frame {
    BOOL on = HOUnblocked((HOToggle)index);
    UIColor *accent = HOAccentColor();
    UIColor *off = hoTheme == 0 ? [UIColor colorWithWhite:0.16 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    HOTile *tile = [HOTile buttonWithType:UIButtonTypeCustom];
    tile.frame = frame;
    tile.hoIndex = index;
    tile.layer.cornerRadius = 12;
    tile.layer.borderWidth = 1.0;
    tile.layer.borderColor = on ? accent.CGColor : [UIColor colorWithWhite:0.45 alpha:1.0].CGColor;
    tile.backgroundColor = on ? accent : off;
    [tile setImage:HOIconImage(HOIconForToggle((HOToggle)index), 13.0) forState:UIControlStateNormal];
    tile.tintColor = on ? [HOAccentTextColor() colorWithAlphaComponent:0.92] : [UIColor colorWithWhite:1.0 alpha:0.82];
    tile.imageView.tintColor = tile.tintColor;
    tile.imageEdgeInsets = UIEdgeInsetsMake(0.0, -2.0, 0.0, 3.0);
    tile.titleEdgeInsets = UIEdgeInsetsMake(0.0, 3.0, 0.0, -3.0);
    [tile setTitle:title forState:UIControlStateNormal];
    [tile setTitleColor:on ? HOAccentTextColor() : UIColor.whiteColor forState:UIControlStateNormal];
    tile.titleLabel.font = [UIFont boldSystemFontOfSize:12];
    tile.titleLabel.numberOfLines = 2;
    tile.accessibilityLabel = title;
    [tile addTarget:self action:@selector(toggleTile:) forControlEvents:UIControlEventTouchUpInside];
    return tile;
}

+ (UIView *)buildPanel {
    UIColor *accent = HOAccentColor();
    UIColor *card = hoTheme == 0 ? [UIColor colorWithRed:26.0 / 255.0 green:29.0 / 255.0 blue:41.0 / 255.0 alpha:hoMenuAlpha] : [UIColor colorWithWhite:1.0 alpha:hoMenuAlpha];
    UIColor *sidebarColor = hoTheme == 0 ? [UIColor colorWithRed:10.0 / 255.0 green:11.0 / 255.0 blue:21.0 / 255.0 alpha:hoMenuAlpha] : [UIColor colorWithWhite:1.0 alpha:hoMenuAlpha];
    UIColor *background = hoTheme == 0 ? [UIColor colorWithRed:8.0 / 255.0 green:9.0 / 255.0 blue:18.0 / 255.0 alpha:0.96 * hoMenuAlpha] : [UIColor colorWithWhite:1.0 alpha:0.96 * hoMenuAlpha];
    UIColor *off = hoTheme == 0 ? [UIColor colorWithWhite:0.16 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    CGSize bounds = HOGeometryBounds();
    CGFloat width = MIN(HO_PANEL_WIDTH, bounds.width - 20.0);
    CGFloat height = MIN(HO_PANEL_HEIGHT, MIN(bounds.height - 20.0, width * 0.62));

    UIVisualEffectView *panel = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:hoTheme == 0 ? UIBlurEffectStyleDark : UIBlurEffectStyleLight]];
    panel.frame = CGRectMake(0, 0, width, height);
    panel.layer.cornerRadius = 18;
    panel.layer.borderWidth = 0.5;
    panel.layer.borderColor = hoTheme == 0 ? [UIColor colorWithWhite:1.0 alpha:0.14].CGColor : [UIColor colorWithWhite:0.0 alpha:0.12].CGColor;
    panel.clipsToBounds = YES;
    panel.contentView.backgroundColor = UIColor.clearColor;

    UIView *backdrop = [[UIView alloc] initWithFrame:panel.bounds];
    backdrop.tag = HO_OPACITY_BG_TAG;
    backdrop.backgroundColor = background;
    [panel.contentView addSubview:backdrop];

    UIView *accentBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 3)];
    accentBar.backgroundColor = accent;
    [panel.contentView addSubview:accentBar];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    pan.cancelsTouchesInView = NO;
    pan.delaysTouchesBegan = NO;
    [panel addGestureRecognizer:pan];
    UIPinchGestureRecognizer *pinch = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(handlePinch:)];
    pinch.cancelsTouchesInView = NO;
    [panel addGestureRecognizer:pinch];

    UIView *sidebar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, HO_SIDEBAR_WIDTH, height)];
    sidebar.tag = HO_OPACITY_SIDEBAR_TAG;
    sidebar.backgroundColor = sidebarColor;
    [panel.contentView addSubview:sidebar];

    NSArray<NSDictionary *> *tabs = @[
        @{@"title": HOLocalized5(@"Chức năng", @"Functions", @"功能", @"Fonctions", @"Funciones"), @"glyph": @(HOIconGlyphEye)},
        @{@"title": HOLocalized5(@"Cài đặt", @"Settings", @"设置", @"Réglages", @"Ajustes"), @"glyph": @(HOIconGlyphSettings)},
        @{@"title": HOLocalized5(@"Tài khoản", @"Account", @"账户", @"Compte", @"Cuenta"), @"glyph": @(HOIconGlyphUser)}
    ];
    CGFloat tabGap = 6.0;
    CGFloat tabHeight = 64.0;
    for (NSInteger index = 0; index < tabs.count; index++) {
        NSDictionary *tabInfo = tabs[index];
        UIButton *tab = HOIconButton((HOIconGlyph)[tabInfo[@"glyph"] integerValue],
                                     (NSString *)tabInfo[@"title"],
                                     CGRectMake(6.0, 8.0 + index * (tabHeight + tabGap), HO_SIDEBAR_WIDTH - 12.0, tabHeight),
                                     self,
                                     @selector(switchTabButton:),
                                     hoTab == index);
        tab.tag = index;
        [sidebar addSubview:tab];
    }

    CGFloat contentWidth = width - HO_SIDEBAR_WIDTH;
    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(HO_SIDEBAR_WIDTH, 0, contentWidth, height)];
    scroll.showsVerticalScrollIndicator = NO;
    CGFloat extra = hoTab == 0 ? 1140.0 : hoTab == 1 ? 380.0 : 720.0;
    scroll.contentSize = CGSizeMake(contentWidth, height + extra);
    [panel.contentView addSubview:scroll];

    NSInteger safeTab = MIN(MAX(hoTab, 0), (NSInteger)tabs.count - 1);
    [scroll addSubview:[self labelWithText:(NSString *)tabs[safeTab][@"title"] frame:CGRectMake(10, 8, 120, 24) fontSize:14 bold:YES]];
    SEL themeAction = hoTheme == 0 ? @selector(useLightTheme) : @selector(useDarkTheme);
    UIButton *themeButton = HOIconButton(hoTheme == 0 ? HOIconGlyphSun : HOIconGlyphMoon,
                                         nil,
                                         CGRectMake(contentWidth - 64, 6, 28, 28),
                                         self,
                                         themeAction,
                                         NO);
    [scroll addSubview:themeButton];
    UIButton *closeButton = HOIconButton(HOIconGlyphX,
                                         nil,
                                         CGRectMake(contentWidth - 32, 6, 28, 28),
                                         self,
                                         @selector(minimize),
                                         NO);
    [scroll addSubview:closeButton];

    if (hoTab == 0) {
        [self buildFeaturePageInView:scroll accent:accent off:off card:card];
    } else if (hoTab == 1) {
        [self buildSettingsPageInView:scroll accent:accent card:card];
    } else {
        [self buildAccountPageInView:scroll accent:accent card:card];
    }

    UIButton *hideButton = [self buttonWithTitle:HOLocalized5(@"Hide menu", @"Hide menu", @"隐藏菜单", @"Masquer", @"Ocultar") frame:CGRectMake(width - 106, height - 34, 92, 24) action:@selector(hideAll) target:self];
    hideButton.titleLabel.font = [UIFont boldSystemFontOfSize:8];
    hideButton.layer.cornerRadius = 8;
    [panel.contentView addSubview:hideButton];
    [panel.contentView addSubview:[self labelWithText:@"v15 · FENIXCHEAT" frame:CGRectMake(HO_SIDEBAR_WIDTH + 8, height - 28, 120, 13) fontSize:8 bold:NO]];
    panel.transform = CGAffineTransformMakeScale(hoMenuScale, hoMenuScale);
    return panel;
}

+ (void)buildFeaturePageInView:(UIScrollView *)view accent:(UIColor *)accent off:(UIColor *)off card:(UIColor *)card {
    CGFloat y = 58;
    NSArray<NSNumber *> *functionToggles = HOFeatureIndicesForGroup(1);
    NSArray<NSNumber *> *aiToggles = HOFeatureIndicesForGroup(2);
    NSArray<NSNumber *> *bypassToggles = HOFeatureIndicesForGroup(3);
    NSArray<NSArray<NSString *> *> *functionActions = @[
        @[@"Chụp đề", NSStringFromSelector(@selector(captureQuestion))],
        @[@"Lưu câu hỏi", NSStringFromSelector(@selector(saveQuestion))],
        @[@"Reset session", NSStringFromSelector(@selector(resetSession))]
    ];
    NSArray<NSArray<NSString *> *> *aiActions = @[
        @[@"Giải câu hỏi", NSStringFromSelector(@selector(solveQuestion))],
        @[@"Danh sách bài", NSStringFromSelector(@selector(showQuestionList))],
        @[@"Copy kết quả", NSStringFromSelector(@selector(copyAIResult))],
        @[@"Lịch sử giải", NSStringFromSelector(@selector(showAIHistory))],
        @[@"Cấu hình API", NSStringFromSelector(@selector(toggleAPISection))]
    ];
    y = [self buildGroupInView:view y:y group:1 title:HOLocalized5(@"Chức năng", @"Functions", @"功能", @"Fonctions", @"Funciones") accent:accent off:off card:card toggles:functionToggles actions:functionActions];
    y += 10;
    y = [self buildGroupInView:view y:y group:2 title:@"AI" accent:accent off:off card:card toggles:aiToggles actions:aiActions];
    y += 10;
    y = [self buildGroupInView:view y:y group:3 title:HOLocalized5(@"Bypass", @"Bypass", @"绕过", @"Bypass", @"Bypass") accent:accent off:off card:card toggles:bypassToggles actions:@[]];
    y += 10;
    CGFloat width = view.bounds.size.width - 20;
    [view addSubview:HOIconButton(HOIconGlyphMinus,
                                  HOLocalized5(@"Thu nhỏ", @"Minimize", @"缩小", @"Réduire", @"Minimizar"),
                                  CGRectMake(10, y, (width - 8) / 2, 46),
                                  self,
                                  @selector(minimize),
                                  NO)];
    [view addSubview:HOIconButton(HOIconGlyphRotateCcw,
                                  HOLocalized5(@"Reset zoom", @"Reset zoom", @"重置缩放", @"Réinitialiser zoom", @"Restablecer zoom"),
                                  CGRectMake(10 + (width - 8) / 2 + 8, y, (width - 8) / 2, 46),
                                  self,
                                  @selector(resetZoom),
                                  NO)];
}

+ (CGFloat)buildGroupInView:(UIScrollView *)view y:(CGFloat)y group:(NSInteger)group title:(NSString *)title accent:(UIColor *)accent off:(UIColor *)off card:(UIColor *)card toggles:(NSArray<NSNumber *> *)toggles actions:(NSArray<NSArray<NSString *> *> *)actions {
    CGFloat x = 10;
    CGFloat fullWidth = view.bounds.size.width - 20;
    BOOL anyOn = NO;
    for (NSNumber *value in toggles) {
        if (HOUnblocked((HOToggle)value.integerValue)) {
            anyOn = YES;
            break;
        }
    }
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(x, y, fullWidth, 54)];
    header.tag = HO_OPACITY_CARD_TAG;
    header.backgroundColor = card;
    header.layer.cornerRadius = 14;
    header.layer.borderWidth = 1.0;
    header.layer.borderColor = anyOn ? accent.CGColor : [UIColor colorWithWhite:0.45 alpha:1.0].CGColor;
    [view addSubview:header];

    [header addSubview:[self labelWithText:title frame:CGRectMake(12, 13, fullWidth - 100, 24) fontSize:13 bold:YES]];
    SEL toggleAction = group == 1 ? @selector(toggleAllParent) : group == 2 ? @selector(toggleAIParent) : @selector(toggleBypassParent);
    UIButton *parentToggle = HOIconButton(HOIconGlyphCheck,
                                          nil,
                                          CGRectMake(fullWidth - 76, 12, 30, 30),
                                          self,
                                          toggleAction,
                                          anyOn);
    [header addSubview:parentToggle];

    UIButton *arrow = HOIconButton(hoExpandedGroup == group ? HOIconGlyphChevronUp : HOIconGlyphChevronDown,
                                   nil,
                                   CGRectMake(fullWidth - 40, 12, 30, 30),
                                   self,
                                   @selector(expandGroupButton:),
                                   hoExpandedGroup == group);
    arrow.tag = group;
    [header addSubview:arrow];

    CGFloat nextY = y + 60;
    if (hoExpandedGroup == group) {
        NSInteger count = toggles.count + actions.count;
        CGFloat rowHeight = 44.0;
        CGFloat containerX = x + 10.0;
        CGFloat containerWidth = fullWidth - 20.0;
        CGFloat containerHeight = count * rowHeight + 12.0;
        UIView *children = [[UIView alloc] initWithFrame:CGRectMake(containerX, nextY, containerWidth, containerHeight)];
        children.tag = HO_OPACITY_CARD_TAG;
        children.backgroundColor = card;
        children.layer.cornerRadius = 12;
        children.layer.borderWidth = 1.2;
        children.layer.borderColor = accent.CGColor;
        children.clipsToBounds = YES;
        [view addSubview:children];

        UIView *connector = [[UIView alloc] initWithFrame:CGRectMake(x + fullWidth - 27.0, y + 54.0, 2.0, 8.0)];
        connector.backgroundColor = accent;
        [view addSubview:connector];

        for (NSInteger index = 0; index < count; index++) {
            CGRect frame = CGRectMake(8.0, 6.0 + index * rowHeight, containerWidth - 16.0, rowHeight - 5.0);
            if (index < (NSInteger)toggles.count) {
                HOToggle toggle = (HOToggle)toggles[index].integerValue;
                HOTile *tile = [self tileWithTitle:HOFeatureTitle(toggle) index:toggle frame:frame];
                tile.titleLabel.font = [UIFont boldSystemFontOfSize:11];
                tile.titleLabel.numberOfLines = 1;
                [children addSubview:tile];
            } else {
                NSArray<NSString *> *action = actions[index - toggles.count];
                UIButton *tile = [self buttonWithTitle:action[0] frame:frame action:NSSelectorFromString(action[1]) target:self];
                tile.layer.cornerRadius = 9;
                tile.tag = HO_OPACITY_CARD_TAG;
                tile.backgroundColor = card;
                tile.titleLabel.font = [UIFont boldSystemFontOfSize:11];
                tile.titleLabel.numberOfLines = 1;
                [tile setTitleColor:[self textColor] forState:UIControlStateNormal];
                HOIconAttachTrailingIcon(tile, HOIconForActionSelector(action[1]), [self textColor]);
                [children addSubview:tile];
            }
        }
        nextY += containerHeight + 10.0;
    }
    return nextY;
}

+ (void)buildSettingsPageInView:(UIScrollView *)view accent:(UIColor *)accent card:(UIColor *)card {
    CGFloat x = 10;
    CGFloat fullWidth = view.bounds.size.width - 20;

    UIView *stream = [[UIView alloc] initWithFrame:CGRectMake(x, 0, fullWidth, 64)];
    stream.tag = HO_OPACITY_CARD_TAG;
    stream.layer.cornerRadius = 12;
    stream.backgroundColor = card;
    UIImageView *streamIcon = HOIconView(HOIconGlyphMonitor, 24.0, accent);
    streamIcon.frame = CGRectMake(10, 16, 28, 28);
    [stream addSubview:streamIcon];
    [stream addSubview:[self labelWithText:HOLocalized5(@"Chế độ Stream", @"Stream mode", @"投屏模式", @"Mode flux", @"Modo transmisión") frame:CGRectMake(44, 8, 150, 24) fontSize:13 bold:YES]];
    UISwitch *streamSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(fullWidth - 58, 16, 49, 31)];
    streamSwitch.on = hoStreamMode;
    streamSwitch.onTintColor = accent;
    [streamSwitch addTarget:self action:@selector(toggleStreamMode) forControlEvents:UIControlEventValueChanged];
    [stream addSubview:streamSwitch];
    [view addSubview:stream];

    UIView *colorRow = [[UIView alloc] initWithFrame:CGRectMake(x, 76, fullWidth, 78)];
    colorRow.tag = HO_OPACITY_CARD_TAG;
    colorRow.layer.cornerRadius = 12;
    colorRow.backgroundColor = card;
    [colorRow addSubview:[self labelWithText:HOLocalized5(@"Màu sắc", @"Color", @"颜色", @"Couleur", @"Color") frame:CGRectMake(12, 8, 180, 22) fontSize:13 bold:YES]];
    NSArray<UIColor *> *swatches = @[
        [UIColor colorWithWhite:1.0 alpha:1.0],
        [UIColor colorWithRed:0.30 green:0.86 blue:0.52 alpha:1.0],
        [UIColor colorWithRed:0.95 green:0.25 blue:0.25 alpha:1.0],
        [UIColor colorWithRed:0.66 green:0.42 blue:0.98 alpha:1.0],
        [UIColor colorWithRed:240.0 / 255.0 green:68.0 / 255.0 blue:29.0 / 255.0 alpha:1.0],
        [UIColor colorWithRed:1.0 green:0.78 blue:0.18 alpha:1.0],
        [UIColor colorWithRed:0.18 green:0.78 blue:0.95 alpha:1.0]
    ];
    for (NSInteger index = 0; index < swatches.count; index++) {
        UIButton *swatch = [UIButton buttonWithType:UIButtonTypeCustom];
        swatch.frame = CGRectMake(12 + index * 36, 40, 28, 26);
        swatch.tag = index;
        swatch.layer.cornerRadius = 8;
        swatch.backgroundColor = swatches[index];
        swatch.layer.borderWidth = index == hoAccentColorIndex ? 3.0 : 0.5;
        swatch.layer.borderColor = index == hoAccentColorIndex ? [self textColor].CGColor : UIColor.clearColor.CGColor;
        [swatch addTarget:self action:@selector(selectColor:) forControlEvents:UIControlEventTouchUpInside];
        [colorRow addSubview:swatch];
    }
    [view addSubview:colorRow];

    UIView *alphaRow = [[UIView alloc] initWithFrame:CGRectMake(x, 166, fullWidth, 82)];
    alphaRow.tag = HO_OPACITY_CARD_TAG;
    alphaRow.layer.cornerRadius = 12;
    alphaRow.backgroundColor = card;
    [alphaRow addSubview:[self labelWithText:HOLocalized5(@"Độ trong suốt menu", @"Menu opacity", @"菜单透明度", @"Opacité", @"Opacidad") frame:CGRectMake(12, 8, 180, 22) fontSize:13 bold:YES]];
    UILabel *alphaValue = [self labelWithText:[NSString stringWithFormat:@"%.2f", hoMenuAlpha] frame:CGRectMake(fullWidth - 74, 8, 62, 22) fontSize:12 bold:YES];
    alphaValue.tag = HO_ALPHA_LABEL_TAG;
    [alphaRow addSubview:alphaValue];
    UISlider *alphaSlider = [[UISlider alloc] initWithFrame:CGRectMake(12, 42, fullWidth - 24, 24)];
    alphaSlider.minimumValue = 0.10;
    alphaSlider.maximumValue = 1.0;
    alphaSlider.value = hoMenuAlpha;
    alphaSlider.tintColor = accent;
    [alphaSlider addTarget:self action:@selector(alphaChanged:) forControlEvents:UIControlEventValueChanged];
    [alphaRow addSubview:alphaSlider];
    [view addSubview:alphaRow];

    UIView *languageRow = [[UIView alloc] initWithFrame:CGRectMake(x, 260, fullWidth, 64)];
    languageRow.tag = HO_OPACITY_CARD_TAG;
    languageRow.layer.cornerRadius = 12;
    languageRow.backgroundColor = card;
    [languageRow addSubview:[self labelWithText:HOLocalized5(@"Ngôn ngữ", @"Language", @"语言", @"Langue", @"Idioma") frame:CGRectMake(12, 20, 120, 24) fontSize:13 bold:YES]];
    NSArray<NSString *> *languageNames = @[@"Tiếng Việt", @"English", @"Tiếng Trung", @"Tiếng Pháp", @"Tiếng Tây Ban Nha"];
    NSString *languageTitle = languageNames[(NSUInteger)MIN(MAX(hoLanguage, 0), 4)];
    UIButton *languageButton = [self buttonWithTitle:languageTitle frame:CGRectMake(fullWidth - 150, 14, 138, 36) action:@selector(languageTapped) target:self];
    languageButton.titleLabel.font = [UIFont systemFontOfSize:12];
    HOIconAttachTrailingIcon(languageButton, HOIconGlyphGlobe, [self textColor]);
    [languageRow addSubview:languageButton];
    [view addSubview:languageRow];

    UIView *apiRow = [[UIView alloc] initWithFrame:CGRectMake(x, 336, fullWidth, 64)];
    apiRow.tag = HO_OPACITY_CARD_TAG;
    apiRow.layer.cornerRadius = 12;
    apiRow.backgroundColor = card;
    [apiRow addSubview:[self labelWithText:@"API" frame:CGRectMake(12, 20, 100, 24) fontSize:13 bold:YES]];
    UIButton *apiButton = [self buttonWithTitle:@"API" frame:CGRectMake(fullWidth - 112, 14, 100, 36) action:@selector(toggleAPISection) target:self];
    apiButton.titleLabel.font = [UIFont systemFontOfSize:12];
    HOIconAttachTrailingIcon(apiButton, hoAPIShown ? HOIconGlyphChevronUp : HOIconGlyphChevronDown, [self textColor]);
    [apiRow addSubview:apiButton];
    [view addSubview:apiRow];

    CGFloat nextY = 412;
    if (hoAPIShown) {
        UITextField *key = [self textFieldWithPlaceholder:@"API key" frame:CGRectMake(x, nextY, fullWidth, 34) tag:HO_KEY_FIELD_TAG secure:YES];
        key.text = hoAIKey;
        [view addSubview:key];
        nextY += 46;
    }
    [view addSubview:[self buttonWithTitle:HOLocalized5(@"Reset zoom", @"Reset zoom", @"重置缩放", @"Réinitialiser zoom", @"Restablecer zoom") frame:CGRectMake(x, nextY, fullWidth, 42) action:@selector(resetZoom) target:self]];
}

+ (void)buildAccountPageInView:(UIScrollView *)view accent:(UIColor *)accent card:(UIColor *)card {
    CGFloat x = 10;
    CGFloat fullWidth = view.bounds.size.width - 20;
    CGFloat cardWidth = (fullWidth - 8) / 2;
    NSDictionary *info = NSBundle.mainBundle.infoDictionary;
    NSString *bundle = HOStringValue(info[@"CFBundleIdentifier"]);
    NSString *version = HOStringValue(info[@"CFBundleShortVersionString"]);
    NSString *build = HOStringValue(info[@"CFBundleVersion"]);
    HOAIProvider provider = HOAIProviderForKey(hoAIKey);
    NSString *keyState = hoAIKey.length > 0 ? HOLocalized5(@"Đã lưu", @"Saved", @"已保存", @"Enregistré", @"Guardada") : HOLocalized5(@"Chưa có", @"Missing", @"未设置", @"Manquant", @"Falta");
    NSString *resultState = hoAIResult.length > 0 ? HOLocalized5(@"Có kết quả", @"Has result", @"有结果", @"Résultat prêt", @"Hay resultado") : HOLocalized5(@"Chưa có", @"None", @"无", @"Aucun", @"Ninguno");
    __block CGFloat y = 58;

    void (^addSection)(NSString *, NSArray<NSArray<NSString *> *> *) = ^(NSString *title, NSArray<NSArray<NSString *> *> *rows) {
        UILabel *section = [self labelWithText:title frame:CGRectMake(x, y, fullWidth, 20) fontSize:12 bold:YES];
        section.textColor = accent;
        [view addSubview:section];
        y += 28;
        for (NSInteger index = 0; index < rows.count; index++) {
            UIView *item = [[UIView alloc] initWithFrame:CGRectMake(x + (index % 2) * (cardWidth + 8), y + (index / 2) * 72, cardWidth, 64)];
            item.tag = HO_OPACITY_CARD_TAG;
            item.layer.cornerRadius = 10;
            item.backgroundColor = card;
            [item addSubview:[self labelWithText:rows[index][0] frame:CGRectMake(8, 4, cardWidth - 16, 14) fontSize:10 bold:YES]];
            UILabel *value = [self labelWithText:rows[index][1] frame:CGRectMake(8, 22, cardWidth - 16, 34) fontSize:11 bold:NO];
            value.numberOfLines = 2;
            value.lineBreakMode = NSLineBreakByTruncatingMiddle;
            [item addSubview:value];
            [view addSubview:item];
        }
        y += ((rows.count + 1) / 2) * 72 + 8;
    };

    addSection(HOLocalized5(@"Thiết bị", @"Device", @"设备", @"Appareil", @"Dispositivo"), @[
        @[@"MÁY", UIDevice.currentDevice.model],
        @[@"IOS", UIDevice.currentDevice.systemVersion],
        @[@"APP", [NSString stringWithFormat:@"%@ (%@)", version, build]],
        @[@"BUNDLE", bundle],
        @[@"TƯƠNG THÍCH", [NSString stringWithFormat:@"FENIX · iOS %@", UIDevice.currentDevice.systemVersion]]
    ]);
    addSection(HOLocalized5(@"Bảo mật", @"Security", @"安全", @"Sécurité", @"Seguridad"), @[
        @[@"JAILBREAK", HOJailbreakDetected() ? @"YES" : @"NO"],
        @[@"HOOK", @"FENIX"],
        @[@"TOKEN", HOMaskedStoredToken()],
        @[@"UUID", HOFakeUUIDString()]
    ]);
    addSection(HOLocalized5(@"AI status", @"AI status", @"AI 状态", @"Statut IA", @"Estado IA"), @[
        @[@"PROVIDER", HOAIProviderName(provider)],
        @[@"MODEL", hoAIModel ?: @""],
        @[@"API KEY", keyState],
        @[@"RESULT", resultState]
    ]);
    addSection(HOLocalized5(@"Mạng", @"Network", @"网络", @"Réseau", @"Red"), @[
        @[@"IP", HOLocalIP()],
        @[@"ENDPOINT", hoAIEndpoint ?: @""],
        @[@"WIFI", HOLocalized5(@"Đang dùng", @"Active", @"使用中", @"Actif", @"Activa")]
    ]);
}

+ (void)change:(HOSwitch *)sender {
    HOApplyToggle((HOToggle)sender.hoIndex, sender.isOn);
    if (hoMenuWindow && !hoMenuWindow.hidden) {
        [self redraw];
    }
}

+ (void)toggleTile:(HOTile *)sender {
    HOToggle index = (HOToggle)sender.hoIndex;
    if (index < 0 || index >= HOToggleCount) {
        return;
    }
    BOOL next = !HOUnblocked(index);
    HOApplyToggle(index, next);
    UIColor *accent = HOAccentColor();
    UIColor *off = hoTheme == 0 ? [UIColor colorWithWhite:0.16 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    [UIView animateWithDuration:0.10 animations:^{
        sender.alpha = 0.15;
    } completion:^(BOOL finished) {
        sender.backgroundColor = next ? accent : off;
        sender.layer.borderColor = next ? accent.CGColor : [UIColor colorWithWhite:0.45 alpha:1.0].CGColor;
        [sender setTitleColor:next ? HOAccentTextColor() : UIColor.whiteColor forState:UIControlStateNormal];
        [UIView animateWithDuration:0.10 animations:^{
            sender.alpha = 1.0;
        } completion:^(BOOL finished) {
            [self redrawIfVisible];
        }];
    }];
}

+ (void)switchTab:(NSInteger)tab {
    NSInteger nextTab = MIN(MAX(tab, 0), 2);
    BOOL visible = hoMenuWindow && !hoMenuWindow.hidden && !hoIconVisible;
    UIScrollView *oldScroll = visible ? HOContentScrollView([self menuPanel]) : nil;
    void (^apply)(void) = ^{
        hoTab = nextTab;
        if (hoTab == 0 && hoExpandedGroup < 1) {
            hoExpandedGroup = 1;
        }
        if (!visible) {
            [self show];
            return;
        }
        [self redraw];
        UIScrollView *newScroll = HOContentScrollView([self menuPanel]);
        if (!newScroll) {
            return;
        }
        newScroll.alpha = 0.0;
        [UIView animateWithDuration:0.18 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            newScroll.alpha = 1.0;
        } completion:nil];
    };
    if (oldScroll && nextTab != hoTab) {
        [UIView animateWithDuration:0.12 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            oldScroll.alpha = 0.25;
        } completion:^(BOOL finished) {
            apply();
        }];
        return;
    }
    apply();
}

+ (void)switchTabButton:(UIButton *)button {
    [self switchTab:button.tag];
}

+ (void)toggleAllParent {
    NSArray<NSNumber *> *indices = HOFeatureIndicesForGroup(1);
    BOOL allOn = YES;
    for (NSNumber *value in indices) {
        if (!HOUnblocked((HOToggle)value.integerValue)) {
            allOn = NO;
            break;
        }
    }
    for (NSNumber *value in indices) {
        HOApplyToggle((HOToggle)value.integerValue, !allOn);
    }
    [self redrawIfVisible];
}

+ (void)toggleAIParent {
    NSArray<NSNumber *> *indices = HOFeatureIndicesForGroup(2);
    BOOL allOn = YES;
    for (NSNumber *value in indices) {
        if (!HOUnblocked((HOToggle)value.integerValue)) {
            allOn = NO;
            break;
        }
    }
    for (NSNumber *value in indices) {
        HOApplyToggle((HOToggle)value.integerValue, !allOn);
    }
    [self redrawIfVisible];
}

+ (void)toggleBypassParent {
    NSArray<NSNumber *> *indices = HOFeatureIndicesForGroup(3);
    BOOL allOn = YES;
    for (NSNumber *value in indices) {
        if (!HOUnblocked((HOToggle)value.integerValue)) {
            allOn = NO;
            break;
        }
    }
    for (NSNumber *value in indices) {
        HOApplyToggle((HOToggle)value.integerValue, !allOn);
    }
    [self redrawIfVisible];
}

+ (void)expandGroupButton:(UIButton *)button {
    NSInteger nextGroup = hoExpandedGroup == button.tag ? 0 : button.tag;
    UIScrollView *oldScroll = HOContentScrollView([self menuPanel]);
    void (^apply)(void) = ^{
        hoExpandedGroup = nextGroup;
        [self redrawIfVisible];
        UIScrollView *newScroll = HOContentScrollView([self menuPanel]);
        if (!newScroll) {
            return;
        }
        newScroll.alpha = 0.0;
        [UIView animateWithDuration:0.18 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            newScroll.alpha = 1.0;
        } completion:nil];
    };
    if (!oldScroll) {
        apply();
        return;
    }
    [UIView animateWithDuration:0.12 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        oldScroll.alpha = 0.25;
    } completion:^(BOOL finished) {
        apply();
    }];
}

+ (void)toggleAPISection {
    hoAPIShown = !hoAPIShown;
    [self switchTab:1];
}

+ (void)allOn {
    for (NSInteger index = 0; index < HOToggleCount; index++) {
        HOApplyToggle((HOToggle)index, YES);
    }
    if (hoMenuWindow && !hoMenuWindow.hidden && !hoIconVisible) {
        [self redraw];
    }
}

+ (void)allOff {
    for (NSInteger index = 0; index < HOToggleCount; index++) {
        HOApplyToggle((HOToggle)index, NO);
    }
    if (hoMenuWindow && !hoMenuWindow.hidden && !hoIconVisible) {
        [self redraw];
    }
}

+ (UIView *)menuPanel {
    for (UIView *view in hoMenuWindow.subviews.copy) {
        if (view.tag != HO_ICON_TAG) {
            return view;
        }
    }
    return nil;
}

+ (void)showFunctions {
    [self switchTab:0];
}

+ (void)showSettings {
    [self switchTab:1];
}

+ (void)showAccount {
    HOEnsureAIHandler();
    [self switchTab:2];
}

+ (void)solveQuestion {
    HOEnsureAIHandler();
    if (!HOCurrentWebView()) {
        return;
    }
    if (hoSolveButtonInjected) {
        HORemoveSolveButton();
        return;
    }
    HOInjectSolveButton();
    hoSolveButtonInjected = YES;
}

+ (void)showQuestionList {
    HOEnsureAIHandler();
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *controller = [self topViewController];
        if (!controller) {
            return;
        }
        __block NSArray<NSDictionary *> *entries = @[];
        if (hoQuestionQueue) {
            dispatch_sync(hoQuestionQueue, ^{
                entries = [hoQuestionSets copy] ?: @[];
            });
        }
        if (entries.count == 0) {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"FENIXCHEAT" message:HOLocalized(@"Chưa thấy API danh sách bài. Vào bài/thi để app tải danh sách rồi mở lại menu.", @"No exam list captured yet. Open an exam screen so the app loads its list, then reopen the menu.", @"尚未捕获题目列表。请先打开考试页面加载列表。") preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:HOLocalized(@"Đóng", @"Close", @"关闭") style:UIAlertActionStyleCancel handler:nil]];
            [controller presentViewController:alert animated:YES completion:nil];
            return;
        }
        UIAlertController *sheet = [UIAlertController alertControllerWithTitle:HOLocalized(@"Chọn bài cần làm", @"Choose an exam", @"选择题目") message:[NSString stringWithFormat:@"%lu bài đã lọc", (unsigned long)entries.count] preferredStyle:UIAlertControllerStyleActionSheet];
        NSInteger limit = MIN((NSInteger)entries.count, 12);
        for (NSInteger index = 0; index < limit; index++) {
            NSDictionary *entry = entries[(NSUInteger)index];
            NSString *title = HOStringValue(entry[@"title"]);
            NSString *identifier = HOStringValue(entry[@"id"]);
            if (identifier.length > 0) {
                title = [NSString stringWithFormat:@"%@ · %@", title, identifier];
            }
            [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                HOOpenQuestionSet(entry);
            }]];
        }
        [sheet addAction:[UIAlertAction actionWithTitle:HOLocalized(@"Đóng", @"Close", @"关闭") style:UIAlertActionStyleCancel handler:nil]];
        if (sheet.popoverPresentationController) {
            sheet.popoverPresentationController.sourceView = controller.view;
            sheet.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(controller.view.bounds), CGRectGetMidY(controller.view.bounds), 1.0, 1.0);
            sheet.popoverPresentationController.permittedArrowDirections = 0;
        }
        [controller presentViewController:sheet animated:YES completion:nil];
    });
}

+ (void)configChanged:(UITextField *)field {
    if (field.tag == HO_KEY_FIELD_TAG) {
        HOApplyAIKey(field.text ?: @"");
    }
}

+ (void)copyAIResult {
    if (hoAIResult.length > 0) {
        [UIPasteboard generalPasteboard].string = hoAIResult;
    }
}

+ (void)HOFetchQuestionText:(void (^)(NSString *))completion {
    WKWebView *webView = HOCurrentWebView();
    if (!webView) {
        if (completion) {
            completion(@"");
        }
        return;
    }
    NSString *script = @"(function(){var sels=['.question-text','.cau-hoi','.question','.content','#question','article','main'];var el=document.body;for(var i=0;i<sels.length;i++){var x=document.querySelector(sels[i]);if(x&&x.innerText&&x.innerText.trim().length>10){el=x;break;}}return el?el.innerText.slice(0,4000):'';})()";
    HOEvaluateOriginal(webView, script, ^(id result, __unused NSError *error) {
        NSString *question = [result isKindOfClass:NSString.class] ? result : @"";
        if (completion) {
            completion([question stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]);
        }
    });
}

+ (void)captureQuestion {
    if (!HOUnblocked(HOToggleCaptureQuestion)) {
        return;
    }
    [self HOFetchQuestionText:^(NSString *question) {
        if (question.length == 0) {
            return;
        }
        [UIPasteboard generalPasteboard].string = question;
    }];
}

+ (void)saveQuestion {
    if (!HOUnblocked(HOToggleSaveQuestion)) {
        return;
    }
    [self HOFetchQuestionText:^(NSString *question) {
        if (question.length == 0) {
            return;
        }
        NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
        NSMutableArray *saved = [[defaults arrayForKey:HOSavedQuestionsKey] mutableCopy] ?: [NSMutableArray array];
        [saved addObject:@{@"text": question, @"date": [NSDate date]}];
        if (saved.count > 50) {
            [saved removeObjectsInRange:NSMakeRange(0, saved.count - 50)];
        }
        [defaults setObject:saved forKey:HOSavedQuestionsKey];
        [defaults synchronize];
    }];
}

+ (void)resetSession {
    if (!HOUnblocked(HOToggleResetSession)) {
        return;
    }
    if (hoQuestionQueue) {
        dispatch_sync(hoQuestionQueue, ^{
            [hoQuestionSets removeAllObjects];
        });
    }
    hoAIResult = @"";
    [NSUserDefaults.standardUserDefaults removeObjectForKey:HOSavedQuestionsKey];
    [NSUserDefaults.standardUserDefaults synchronize];
    [self redrawIfVisible];
}

+ (void)showAIHistory {
    UIViewController *controller = [self topViewController];
    if (!controller) {
        return;
    }
    NSString *message = hoAIResult.length > 0 ? (hoAIResult.length > 1200 ? [hoAIResult substringToIndex:1200] : hoAIResult) : HOLocalized(@"Chưa có kết quả giải nào.", @"No AI result yet.", @"暂无解题结果。");
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"AI · FENIXCHEAT" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:HOLocalized(@"Copy", @"Copy", @"复制") style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [HOMenu copyAIResult];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:HOLocalized(@"Đóng", @"Close", @"关闭") style:UIAlertActionStyleCancel handler:nil]];
    [controller presentViewController:alert animated:YES completion:nil];
}

+ (void)toggleStreamMode {
    hoStreamMode = !hoStreamMode;
    [self redrawIfVisible];
}

+ (void)alphaChanged:(UISlider *)slider {
    hoMenuAlpha = slider.value;
    UILabel *value = (UILabel *)[hoMenuWindow viewWithTag:HO_ALPHA_LABEL_TAG];
    value.text = [NSString stringWithFormat:@"%.2f", hoMenuAlpha];
    [self applyOpacity];
}

+ (void)sizeChanged:(UISlider *)slider {
    hoMenuScale = slider.value;
    hoPinchStartScale = hoMenuScale;
    UIView *panel = [self menuPanel];
    panel.transform = CGAffineTransformMakeScale(hoMenuScale, hoMenuScale);
    UILabel *value = (UILabel *)[hoMenuWindow viewWithTag:HO_SIZE_LABEL_TAG];
    value.text = [NSString stringWithFormat:@"%.2f", hoMenuScale];
}

+ (void)languageChanged:(UISegmentedControl *)control {
    hoLanguage = control.selectedSegmentIndex;
    [self redrawIfVisible];
}

+ (void)languageTapped {
    UIViewController *controller = [self topViewController];
    if (!controller) {
        return;
    }
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:HOLocalized5(@"Ngôn ngữ", @"Language", @"语言", @"Langue", @"Idioma") message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray<NSString *> *titles = @[@"Tiếng Việt", @"English", @"Tiếng Trung", @"Tiếng Pháp", @"Tiếng Tây Ban Nha"];
    for (NSInteger index = 0; index < titles.count; index++) {
        [sheet addAction:[UIAlertAction actionWithTitle:titles[index] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            hoLanguage = index;
            [HOMenu redrawIfVisible];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Đóng" style:UIAlertActionStyleCancel handler:nil]];
    if (sheet.popoverPresentationController) {
        sheet.popoverPresentationController.sourceView = controller.view;
        sheet.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(controller.view.bounds), CGRectGetMidY(controller.view.bounds), 1.0, 1.0);
        sheet.popoverPresentationController.permittedArrowDirections = 0;
    }
    [controller presentViewController:sheet animated:YES completion:nil];
}

+ (void)selectColor:(UIButton *)button {
    hoAccentColorIndex = button.tag;
    [self redrawIfVisible];
}

+ (void)useDarkTheme {
    hoTheme = 0;
    [self redrawIfVisible];
}

+ (void)useLightTheme {
    hoTheme = 1;
    [self redrawIfVisible];
}

+ (void)closePanel {
    [self minimize];
}

+ (void)hidePanelOnly {
    if (!hoMenuWindow) {
        return;
    }
    UIView *panel = [self menuPanel];
    [panel removeFromSuperview];
    if (!hoIconVisible) {
        hoMenuWindow.hidden = YES;
    }
}

+ (void)hideAll {
    HORemoveSolveButton();
    [self hide];
}

+ (void)hideForCapture {
    if (!hoStreamMode || hoCaptureHidden || !hoMenuWindow || hoMenuWindow.hidden) {
        return;
    }
    hoCaptureHidden = YES;
    hoMenuWindow.hidden = YES;
}

+ (void)restoreAfterCapture {
    if (!hoCaptureHidden || !hoMenuWindow) {
        return;
    }
    if (@available(iOS 11.0, *)) {
        if (UIScreen.mainScreen.isCaptured) {
            return;
        }
    }
    hoCaptureHidden = NO;
    hoMenuWindow.hidden = NO;
    hoMenuWindow.alpha = 1.0;
}

+ (void)minimize {
    if (!hoMenuWindow) {
        return;
    }
    UIView *panel = nil;
    for (UIView *view in hoMenuWindow.subviews.copy) {
        if (view.tag != HO_ICON_TAG) {
            panel = view;
            break;
        }
    }
    if (!panel) {
        return;
    }
    UIButton *icon = [self floatingIcon];
    CGPoint target = [self floatingIconCenter];
    [UIView animateWithDuration:0.30 delay:0 usingSpringWithDamping:0.82 initialSpringVelocity:0.12 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        panel.center = target;
        panel.transform = CGAffineTransformMakeScale(0.12, 0.12);
        panel.alpha = 0.0;
        panel.layer.cornerRadius = HO_ICON_SIZE / 2;
    } completion:^(BOOL finished) {
        [panel removeFromSuperview];
        icon.center = target;
        icon.alpha = 0.0;
        icon.transform = CGAffineTransformMakeScale(0.25, 0.25);
        [hoMenuWindow addSubview:icon];
        hoIconVisible = YES;
        [UIView animateWithDuration:0.18 delay:0 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
            icon.alpha = 1.0;
            icon.transform = CGAffineTransformIdentity;
        } completion:nil];
    }];
}

+ (void)restore {
    if (hoIconDidPan) {
        return;
    }
    if (!hoMenuWindow) {
        [self show];
        return;
    }
    UIButton *icon = nil;
    for (UIView *view in hoMenuWindow.subviews.copy) {
        if (view.tag == HO_ICON_TAG && [view isKindOfClass:UIButton.class]) {
            icon = (UIButton *)view;
            break;
        }
    }
    if (!icon) {
        [self show];
        return;
    }
    [icon removeFromSuperview];
    [self redraw];
    UIView *panel = [self menuPanel];
    panel.alpha = 0.0;
    [UIView animateWithDuration:0.20 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        panel.alpha = 1.0;
    } completion:nil];
}

+ (void)resetZoom {
    hoMenuScale = HO_DEFAULT_SCALE;
    hoPinchStartScale = HO_DEFAULT_SCALE;
    if (!hoMenuWindow) {
        return;
    }
    for (UIView *view in hoMenuWindow.subviews.copy) {
        if (view.tag == HO_ICON_TAG) {
            continue;
        }
        [UIView animateWithDuration:0.4 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0.1 options:UIViewAnimationOptionAllowUserInteraction animations:^{
            view.center = [self menuCenter];
            view.transform = CGAffineTransformMakeScale(hoMenuScale, hoMenuScale);
        } completion:nil];
    }
}

+ (void)close {
    [self hide];
}

@end

static void HOInstallGesture(void) {
    HOEnsureAIHandler();
    if (!hoGesture) {
        hoGestureTarget = [HOGestureTarget new];
        hoGesture = [[UITapGestureRecognizer alloc] initWithTarget:hoGestureTarget action:@selector(handleTap:)];
        hoGesture.numberOfTouchesRequired = 3;
        hoGesture.numberOfTapsRequired = 1;
        hoGesture.cancelsTouchesInView = NO;
        hoGesture.delaysTouchesBegan = NO;
        hoGesture.delaysTouchesEnded = NO;
        hoGesture.delegate = hoGestureTarget;
    }
    [HOMenu installGesture];
}

__attribute__((constructor)) static void HOEntry(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        hoBlockObservers = [NSMutableArray array];
        hoTargetObservers = [NSMutableArray array];
        hoQuestionQueue = dispatch_queue_create("fenix.question.sets", DISPATCH_QUEUE_SERIAL);
        hoQuestionSets = [NSMutableArray array];
        hoScriptControllers = [NSHashTable weakObjectsHashTable];
        hoAIRegisteredControllers = [NSHashTable weakObjectsHashTable];
        hoHookedMethods = [NSMutableSet set];
        hoPluginOriginals = [NSMutableDictionary dictionary];
        hoLifecycleOriginals = [NSMutableDictionary dictionary];
        hoAIHandler = [HOAIHandler new];
        HOLoadAIConfig();
        [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationUserDidTakeScreenshotNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *notification) {
            if (hoStreamMode) {
                [HOMenu hideForCapture];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [HOMenu restoreAfterCapture];
                });
            }
        }];
        [NSNotificationCenter.defaultCenter addObserverForName:UIScreenCapturedDidChangeNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *notification) {
            if (!hoStreamMode) {
                return;
            }
            if (@available(iOS 11.0, *)) {
                if (UIScreen.mainScreen.isCaptured) {
                    [HOMenu hideForCapture];
                } else {
                    [HOMenu restoreAfterCapture];
                }
            }
        }];
        HOHookNotificationCenter();
        HOHookWebView();
        HOHookSystem();
        HOHookMethodChannels();
        HOHookPlugins();
        HOHookLifecycleDelegates();
        HOHookAlerts();
        dispatch_async(dispatch_get_main_queue(), ^{
            HOInstallGesture();
        });
        [NSNotificationCenter.defaultCenter addObserverForName:UIWindowDidBecomeKeyNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *notification) {
            HOInstallGesture();
        }];
        [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *notification) {
            HOInstallGesture();
        }];
    });
}
