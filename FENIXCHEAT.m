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
#define HO_PANEL_WIDTH 400.0
#define HO_PANEL_HEIGHT 700.0
#define HO_MIN_SCALE 0.55
#define HO_DEFAULT_SCALE 1.0
#define HO_STATUS_LABEL_TAG 981379
#define HO_ICON_SIZE 56.0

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
+ (void)expandFunctions;
+ (void)expandAI;
+ (void)expandGroupButton:(UIButton *)button;
+ (void)openAIConfig;
+ (void)languageTapped;
+ (void)buildFeaturePageInView:(UIScrollView *)view accent:(UIColor *)accent off:(UIColor *)off card:(UIColor *)card group:(NSInteger)group;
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
    HOToggleCount
};

static BOOL hoStates[HOToggleCount] = {NO, NO, NO, NO, NO, NO, NO, NO, NO, NO};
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
static NSInteger hoAccentColorIndex = 0;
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
static NSHashTable<WKUserContentController *> *hoAIRegisteredControllers;
static NSString *hoAIEndpoint = @"";
static NSString *hoAIModel = @"gpt-4o-mini";
static NSString *hoAIKey = @"";
static NSString *hoAIResult = @"";
static NSString *hoFakeUUID;
static BOOL hoAIbusy = NO;
static BOOL hoSolveButtonInjected = NO;
static BOOL hoCaptureHidden = NO;
static NSInteger hoExpandedGroup = 1;

static NSString *const HOAIEndpointKey = @"fenix.ai.endpoint";
static NSString *const HOAIModelKey = @"fenix.ai.model";
static NSString *const HOAIKeyKey = @"fenix.ai.key";

static BOOL HOUnblocked(HOToggle toggle) {
    return hoStates[toggle];
}

static NSString *HOLocalized(NSString *vietnamese, NSString *english, NSString *chinese) {
    if (hoLanguage == 1) {
        return english;
    }
    if (hoLanguage == 2) {
        return chinese;
    }
    return vietnamese;
}

static NSString *HOFeatureTitle(HOToggle toggle) {
    switch (toggle) {
        case HOToggleScreenshot:
            return HOLocalized(@"Chụp màn hình", @"Screenshot", @"截图");
        case HOToggleRecord:
            return HOLocalized(@"Quay màn hình", @"Screen record", @"录屏");
        case HOToggleLogout:
            return HOLocalized(@"Nhật ký hoạt động", @"Activity log", @"活动日志");
        case HOToggleSessionJS:
            return HOLocalized(@"JavaScript", @"JavaScript", @"JavaScript");
        case HOToggleLockWarning:
            return HOLocalized(@"Rời bài", @"Leave page", @"离开页面");
        case HOToggleOnlineStatus:
            return HOLocalized(@"Trực tuyến", @"Online status", @"在线状态");
        case HOToggleDetectHook:
            return HOLocalized(@"Hook hệ thống", @"System hook", @"系统 Hook");
        case HOToggleFakeDevice:
            return HOLocalized(@"Nhà phát triển", @"Developer", @"开发者");
        case HOToggleClipboardLog:
            return HOLocalized(@"Clipboard", @"Clipboard", @"剪贴板");
        case HOToggleFocusBlur:
            return HOLocalized(@"Chế độ tập trung", @"Focus mode", @"专注模式");
        default:
            return @"";
    }
}

static NSArray<NSNumber *> *HOFeatureIndicesForGroup(NSInteger group) {
    if (group == 0) {
        return @[@(HOToggleScreenshot), @(HOToggleRecord), @(HOToggleLogout), @(HOToggleSessionJS)];
    }
    if (group == 1) {
        return @[@(HOToggleLockWarning), @(HOToggleOnlineStatus), @(HOToggleDetectHook), @(HOToggleFocusBlur)];
    }
    return @[@(HOToggleFakeDevice), @(HOToggleClipboardLog)];
}

static void HOLoadAIConfig(void) {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    NSString *endpoint = [defaults stringForKey:HOAIEndpointKey] ?: @"";
    NSString *model = [defaults stringForKey:HOAIModelKey] ?: @"";
    NSString *key = [defaults stringForKey:HOAIKeyKey] ?: @"";
    hoAIEndpoint = endpoint;
    hoAIModel = model.length > 0 ? model : @"gpt-4o-mini";
    hoAIKey = key;
}

static void HOSaveAIConfig(void) {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults setObject:hoAIEndpoint ?: @"" forKey:HOAIEndpointKey];
    [defaults setObject:hoAIModel ?: @"gpt-4o-mini" forKey:HOAIModelKey];
    [defaults setObject:hoAIKey ?: @"" forKey:HOAIKeyKey];
    [defaults synchronize];
}

static UIColor *HOAccentColor(void) {
    NSArray<UIColor *> *colors = @[
        [UIColor colorWithRed:240.0 / 255.0 green:68.0 / 255.0 blue:29.0 / 255.0 alpha:1],
        [UIColor colorWithRed:0.18 green:0.78 blue:0.95 alpha:1],
        [UIColor colorWithRed:0.66 green:0.42 blue:0.98 alpha:1],
        [UIColor colorWithRed:0.30 green:0.86 blue:0.52 alpha:1],
        [UIColor colorWithRed:1.0 green:0.70 blue:0.22 alpha:1]
    ];
    return colors[(NSUInteger)hoAccentColorIndex % colors.count];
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
            return HOLocalized(@"Bật: logout / log chạy lại", @"On: logout / logging works", @"开：允许退出与记录");
        case HOToggleSessionJS:
            return HOLocalized(@"Bật: JS session/device chạy lại", @"On: session/device JS works", @"开：允许会话与设备 JS");
        case HOToggleLockWarning:
            return HOLocalized(@"Bật: không gắn cờ rời bài", @"On: no leave-page flag", @"开：不标记离开页面");
        case HOToggleOnlineStatus:
            return HOLocalized(@"Bật: luôn hiển thị online", @"On: always show online", @"开：始终在线");
        case HOToggleDetectHook:
            return HOLocalized(@"Bật: giấu hook / jailbreak", @"On: hide hook / jailbreak", @"开：隐藏越狱与注入");
        case HOToggleFakeDevice:
            return HOLocalized(@"Bật: fake model / UUID / iOS", @"On: fake model / UUID / iOS", @"开：伪造设备信息");
        case HOToggleClipboardLog:
            return HOLocalized(@"Bật: chặn clipboard / log", @"On: block clipboard / log", @"开：拦截剪贴板与日志");
        case HOToggleFocusBlur:
            return HOLocalized(@"Bật: không mất focus khi rời app", @"On: keep focus when leaving", @"开：离开应用保持焦点");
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
        if (object) {
            HOCollectQuestionSets(object);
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
    WKWebView *webView = HOCurrentWebView();
    if (!webView || answerText.length == 0) {
        return;
    }
    NSString *escaped = HOEscapeJS(answerText);
    NSString *script = [NSString stringWithFormat:@"(function(){var raw='%@';var norm=function(s){return (s||'').normalize('NFD').replace(/[\\u0300-\\u036f]/g,'').toLowerCase().replace(/[^a-z0-9]+/g,' ').trim();};var nraw=norm(raw);var letter='';var marker=nraw.match(/(?:dap an|answer|chon|ket qua|dung)[^a-z0-9]{0,12}([a-e])\\b/);if(marker)letter=marker[1].toUpperCase();if(!letter){var plain=nraw.match(/\\b([a-e])\\s*[.):\\-]/);if(plain)letter=plain[1].toUpperCase();}var idx=nraw.search(/(?:dap an|answer|chon|ket qua)/);var keys=nraw.slice(idx>=0?idx:0).split(' ').filter(function(w){return w.length>3&&({'dap':1,'an':1,'answer':1,'chon':1,'ket':1,'qua':1,'dung':1,'correct':1})[w]!==1;});var candidates=Array.prototype.slice.call(document.querySelectorAll('input[type=radio],input[type=checkbox],[role=radio],[data-option],[data-answer],.option,.answer,.choice,.cau-tra-loi,.dap-an,.select-item,label'));candidates=candidates.filter(function(el){return el.id!=='fenix_solve_btn'&&!el.closest('button,a,[type=submit],[type=button]');});var target=null;function letterOf(el){var text=[el.getAttribute('data-option'),el.getAttribute('data-answer'),el.getAttribute('value'),el.textContent].join(' ');var n=norm(text);return (n.match(/\\b([a-e])\\b/)||[])[1]||'';}if(letter){for(var i=0;i<candidates.length;i++){if(letterOf(candidates[i]).toLowerCase()===letter.toLowerCase()){target=candidates[i];break;}}}if(!target&&letter){var pos=letter.charCodeAt(0)-65;if(pos>=0&&pos<candidates.length)target=candidates[pos];}if(!target&&keys.length){var best=0;for(var j=0;j<candidates.length;j++){var n=norm(candidates[j].textContent);var score=0;for(var k=0;k<keys.length;k++){if(n.indexOf(keys[k])>=0)score++;}if(score>best){best=score;target=candidates[j];}}}if(!target)return 'none';var input=null;if(target.tagName==='INPUT'&&(target.type==='radio'||target.type==='checkbox'))input=target;else input=target.querySelector('input[type=radio],input[type=checkbox]');if(input){input.checked=true;var changeEvent=document.createEvent('HTMLEvents');changeEvent.initEvent('input',true,true);input.dispatchEvent(changeEvent);var changeEvent2=document.createEvent('HTMLEvents');changeEvent2.initEvent('change',true,true);input.dispatchEvent(changeEvent2);}else{var clickEvent=document.createEvent('MouseEvents');clickEvent.initMouseEvent('click',true,true,window,0,0,0,0,0,false,false,false,false,0,null);target.dispatchEvent(clickEvent);}return input?'input':'click';})()", escaped];
    HOEvaluateOriginal(webView, script, nil);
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

static void HOCallAI(NSString *question) {
    if (hoAIbusy) {
        HOPresentAIResult(HOLocalized(@"AI đang xử lý câu trước.", @"AI is still processing.", @"AI 正在处理上一题。"));
        return;
    }
    if (hoAIEndpoint.length == 0 || hoAIKey.length == 0) {
        HOPresentAIResult(HOLocalized(@"Vào tab Tài khoản → nhập API endpoint và key.", @"Open Account tab → enter API endpoint and key.", @"请在账户页填写 API 地址与密钥。"));
        return;
    }
    NSURL *url = [NSURL URLWithString:hoAIEndpoint];
    if (!url) {
        HOPresentAIResult(HOLocalized(@"API endpoint không hợp lệ.", @"Invalid API endpoint.", @"API 地址无效。"));
        return;
    }
    hoAIbusy = YES;
    NSString *prompt = [NSString stringWithFormat:@"%@\n\n%@", HOLocalized(@"Giải câu hỏi trắc nghiệm sau bằng tiếng Việt. Trả lời đáp án đúng và giải thích ngắn gọn.", @"Solve the multiple-choice question in Vietnamese. Give the correct answer and a short explanation.", @"请解答以下选择题，用中文给出正确答案和简短解释。"), question];
    NSDictionary *body = @{
        @"model": hoAIModel.length > 0 ? hoAIModel : @"gpt-4o-mini",
        @"messages": @[@{@"role": @"system", @"content": @"You are a precise exam solver."}, @{@"role": @"user", @"content": prompt}],
        @"temperature": @0.2
    };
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
    [request setValue:[NSString stringWithFormat:@"Bearer %@", hoAIKey] forHTTPHeaderField:@"Authorization"];
    request.HTTPBody = jsonData;
    request.timeoutInterval = 30;
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data, __unused NSURLResponse *response, NSError *error) {
        hoAIbusy = NO;
        if (error) {
            HOPresentAIResult(error.localizedDescription);
            return;
        }
        NSString *answer = HOAIAnswerFromJSON(data);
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
    NSString *script = @"(function(){var sels=['.question-text','.cau-hoi','.question','.content','#question','article','main'];var el=null;for(var i=0;i<sels.length;i++){el=document.querySelector(sels[i]);if(el&&el.innerText&&el.innerText.trim().length>10)break;}if(!el)el=document.body;return el?el.innerText.slice(0,4000):'';})()";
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
    CGSize screen = UIScreen.mainScreen.bounds.size;
    return CGPointMake(screen.width / 2, screen.height / 2);
}

+ (CGPoint)menuCenter {
    CGPoint base = [self baseMenuCenter];
    return CGPointMake(base.x + hoMenuOffset.x, base.y + hoMenuOffset.y);
}

+ (CGPoint)floatingIconCenter {
    if (hoIconCenter.x == 0.0 && hoIconCenter.y == 0.0) {
        CGSize screen = UIScreen.mainScreen.bounds.size;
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
    CGSize screen = UIScreen.mainScreen.bounds.size;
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
    CGSize screen = UIScreen.mainScreen.bounds.size;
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
        hoMenuWindow = [[HOOverlayWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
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
    hoMenuWindow.alpha = hoMenuAlpha;
    [UIView animateWithDuration:0.20 delay:0 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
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
    UIColor *off = hoTheme == 0 ? [UIColor colorWithWhite:0.22 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    HOTile *tile = [HOTile buttonWithType:UIButtonTypeCustom];
    tile.frame = frame;
    tile.hoIndex = index;
    tile.layer.cornerRadius = 14;
    tile.layer.borderWidth = 1.0;
    tile.layer.borderColor = on ? accent.CGColor : UIColor.clearColor.CGColor;
    tile.backgroundColor = on ? accent : off;
    [tile setTitle:title forState:UIControlStateNormal];
    [tile setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    tile.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    tile.titleLabel.numberOfLines = 2;
    tile.accessibilityLabel = title;
    [tile addTarget:self action:@selector(toggleTile:) forControlEvents:UIControlEventTouchUpInside];
    return tile;
}

+ (UIView *)buildPanel {
    UIColor *accent = HOAccentColor();
    UIColor *card = hoTheme == 0 ? [UIColor colorWithRed:32.0 / 255.0 green:35.0 / 255.0 blue:45.0 / 255.0 alpha:1.0] : [UIColor colorWithWhite:1.0 alpha:0.72];
    UIColor *sidebarColor = hoTheme == 0 ? [UIColor colorWithRed:13.0 / 255.0 green:13.0 / 255.0 blue:24.0 / 255.0 alpha:1.0] : [UIColor colorWithWhite:1.0 alpha:0.86];
    UIColor *background = hoTheme == 0 ? [UIColor colorWithRed:11.0 / 255.0 green:11.0 / 255.0 blue:20.0 / 255.0 alpha:1.0] : [UIColor colorWithWhite:1.0 alpha:0.92];
    UIColor *off = hoTheme == 0 ? [UIColor colorWithWhite:0.18 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    CGFloat width = MIN(HO_PANEL_WIDTH, UIScreen.mainScreen.bounds.size.width - 24.0);
    CGFloat height = MIN(HO_PANEL_HEIGHT, UIScreen.mainScreen.bounds.size.height - 40.0);

    UIVisualEffectView *panel = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:hoTheme == 0 ? UIBlurEffectStyleDark : UIBlurEffectStyleLight]];
    panel.frame = CGRectMake(0, 0, width, height);
    panel.layer.cornerRadius = 16;
    panel.layer.borderWidth = 0.5;
    panel.layer.borderColor = hoTheme == 0 ? [UIColor colorWithWhite:1.0 alpha:0.14].CGColor : [UIColor colorWithWhite:0.0 alpha:0.12].CGColor;
    panel.clipsToBounds = YES;
    panel.contentView.backgroundColor = background;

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

    UIView *sidebar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 110, height)];
    sidebar.backgroundColor = sidebarColor;
    [panel.contentView addSubview:sidebar];

    NSArray<NSString *> *tabTitles = @[@"Aimbot", @"Hiển thị", @"Khác", @"CÀI ĐẶT", @"Tài khoản"];
    NSArray<NSString *> *tabIcons = @[@"◎", @"◉", @"✦", @"⚙", @"◎"];
    for (NSInteger index = 0; index < tabTitles.count; index++) {
        UIButton *tab = [self buttonWithTitle:[NSString stringWithFormat:@"%@  %@", tabIcons[index], tabTitles[index]] frame:CGRectMake(6, 78 + index * 58, 98, 50) action:@selector(switchTabButton:) target:self];
        tab.tag = index;
        tab.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
        tab.titleLabel.numberOfLines = 2;
        tab.layer.cornerRadius = 10;
        tab.backgroundColor = hoTab == index ? [accent colorWithAlphaComponent:0.82] : [UIColor clearColor];
        [tab setTitleColor:hoTab == index ? UIColor.whiteColor : [self textColor] forState:UIControlStateNormal];
        [sidebar addSubview:tab];
    }

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(110, 0, width - 110, height)];
    scroll.showsVerticalScrollIndicator = NO;
    scroll.contentSize = CGSizeMake(width - 110, height + 260);
    [panel.contentView addSubview:scroll];

    NSInteger safeTab = MIN(MAX(hoTab, 0), 4);
    UILabel *headerIcon = [self labelWithText:tabIcons[safeTab] frame:CGRectMake(12, 12, 30, 30) fontSize:22 bold:YES];
    headerIcon.textColor = accent;
    [scroll addSubview:headerIcon];
    [scroll addSubview:[self labelWithText:tabTitles[safeTab] frame:CGRectMake(48, 16, 170, 28) fontSize:20 bold:YES]];
    SEL themeAction = hoTheme == 0 ? @selector(useLightTheme) : @selector(useDarkTheme);
    UIButton *themeButton = [self buttonWithTitle:hoTheme == 0 ? @"☾" : @"☀" frame:CGRectMake(width - 110 - 78, 14, 30, 28) action:themeAction target:self];
    themeButton.titleLabel.font = [UIFont systemFontOfSize:18];
    [scroll addSubview:themeButton];
    UIButton *closeButton = [self buttonWithTitle:@"×" frame:CGRectMake(width - 110 - 40, 14, 30, 28) action:@selector(close) target:self];
    closeButton.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [scroll addSubview:closeButton];

    if (hoTab <= 2) {
        [self buildFeaturePageInView:scroll accent:accent off:off card:card group:hoTab];
    } else if (hoTab == 3) {
        [self buildSettingsPageInView:scroll accent:accent card:card];
    } else {
        [self buildAccountPageInView:scroll accent:accent card:card];
    }

    UIButton *hideButton = [self buttonWithTitle:@"HIDE MENU" frame:CGRectMake(width - 100, height - 34, 88, 24) action:@selector(hideAll) target:self];
    hideButton.titleLabel.font = [UIFont boldSystemFontOfSize:9];
    hideButton.layer.cornerRadius = 8;
    [panel.contentView addSubview:hideButton];
    [panel.contentView addSubview:[self labelWithText:@"v8 · FENIXCHEAT" frame:CGRectMake(10, height - 30, 140, 14) fontSize:9 bold:NO]];
    panel.transform = CGAffineTransformMakeScale(hoMenuScale, hoMenuScale);
    return panel;
}

+ (void)buildFeaturePageInView:(UIScrollView *)view accent:(UIColor *)accent off:(UIColor *)off card:(UIColor *)card group:(NSInteger)group {
    CGFloat x = 10;
    CGFloat fullWidth = view.bounds.size.width - 20;
    BOOL anyOn = NO;
    for (NSInteger index = 0; index < HOToggleCount; index++) {
        if (HOUnblocked((HOToggle)index)) {
            anyOn = YES;
            break;
        }
    }
    UIButton *parent = [self buttonWithTitle:HOLocalized(@"CHỨC NĂNG", @"FUNCTIONS", @"功能") frame:CGRectMake(x, 0, fullWidth, 64) action:@selector(toggleAllParent) target:self];
    parent.layer.cornerRadius = 12;
    parent.backgroundColor = anyOn ? accent : off;
    parent.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [parent setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [view addSubview:parent];

    UIButton *arrow = [self buttonWithTitle:@"▾" frame:CGRectMake(x + fullWidth - 42, 72, 36, 28) action:@selector(expandGroupButton:) target:self];
    arrow.tag = group + 1;
    arrow.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    arrow.backgroundColor = hoExpandedGroup == group + 1 ? accent : card;
    [arrow setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [view addSubview:arrow];

    if (hoExpandedGroup == group + 1) {
        NSArray<NSNumber *> *indices = HOFeatureIndicesForGroup(group);
        CGFloat tileWidth = (fullWidth - 8) / 2;
        for (NSInteger index = 0; index < indices.count; index++) {
            NSInteger column = index % 2;
            NSInteger row = index / 2;
            HOToggle toggle = (HOToggle)indices[index].integerValue;
            [view addSubview:[self tileWithTitle:HOFeatureTitle(toggle) index:toggle frame:CGRectMake(x + column * (tileWidth + 8), 108 + row * 88, tileWidth, 76)]];
        }
    }

    if (group == 2) {
        UIButton *aiParent = [self buttonWithTitle:@"AI" frame:CGRectMake(x, 300, fullWidth, 64) action:@selector(openAIConfig) target:self];
        aiParent.layer.cornerRadius = 12;
        aiParent.backgroundColor = (hoAIEndpoint.length > 0 && hoAIKey.length > 0) ? accent : off;
        aiParent.titleLabel.font = [UIFont boldSystemFontOfSize:16];
        [aiParent setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [view addSubview:aiParent];
        UIButton *aiArrow = [self buttonWithTitle:@"▾" frame:CGRectMake(x + fullWidth - 42, 372, 36, 28) action:@selector(expandGroupButton:) target:self];
        aiArrow.tag = 4;
        aiArrow.titleLabel.font = [UIFont boldSystemFontOfSize:14];
        aiArrow.backgroundColor = hoExpandedGroup == 4 ? accent : card;
        [aiArrow setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [view addSubview:aiArrow];
        if (hoExpandedGroup == 4) {
            NSArray<NSString *> *titles = @[@"Giải câu hỏi", @"Danh sách bài", @"Copy kết quả", @"Lịch sử giải", @"Cấu hình AI"];
            NSArray<NSString *> *selectors = @[@"solveQuestion", @"showQuestionList", @"copyAIResult", @"showAIHistory", @"showAccount"];
            CGFloat tileWidth = (fullWidth - 8) / 2;
            for (NSInteger index = 0; index < titles.count; index++) {
                UIButton *tile = [self buttonWithTitle:titles[index] frame:CGRectMake(x + (index % 2) * (tileWidth + 8), 408 + (index / 2) * 88, tileWidth, 76) action:NSSelectorFromString(selectors[index]) target:self];
                tile.layer.cornerRadius = 12;
                tile.backgroundColor = card;
                tile.titleLabel.font = [UIFont boldSystemFontOfSize:13];
                tile.titleLabel.numberOfLines = 2;
                [tile setTitleColor:[self textColor] forState:UIControlStateNormal];
                [view addSubview:tile];
            }
        }
        [view addSubview:[self buttonWithTitle:@"Min" frame:CGRectMake(x, 700, (fullWidth - 8) / 2, 42) action:@selector(minimize) target:self]];
        [view addSubview:[self buttonWithTitle:@"Zoom" frame:CGRectMake(x + (fullWidth - 8) / 2 + 8, 700, (fullWidth - 8) / 2, 42) action:@selector(resetZoom) target:self]];
    }
}

+ (void)buildSettingsPageInView:(UIScrollView *)view accent:(UIColor *)accent card:(UIColor *)card {
    CGFloat x = 10;
    CGFloat fullWidth = view.bounds.size.width - 20;

    UIView *stream = [[UIView alloc] initWithFrame:CGRectMake(x, 0, fullWidth, 64)];
    stream.layer.cornerRadius = 12;
    stream.backgroundColor = card;
    UILabel *streamIcon = [self labelWithText:@"▣" frame:CGRectMake(10, 16, 28, 28) fontSize:22 bold:NO];
    streamIcon.textColor = accent;
    [stream addSubview:streamIcon];
    [stream addSubview:[self labelWithText:@"Chế độ Stream" frame:CGRectMake(44, 8, 150, 24) fontSize:15 bold:YES]];
    UISwitch *streamSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(fullWidth - 58, 16, 49, 31)];
    streamSwitch.on = hoStreamMode;
    streamSwitch.onTintColor = accent;
    [streamSwitch addTarget:self action:@selector(toggleStreamMode) forControlEvents:UIControlEventValueChanged];
    [stream addSubview:streamSwitch];
    [view addSubview:stream];

    UIView *colorRow = [[UIView alloc] initWithFrame:CGRectMake(x, 76, fullWidth, 76)];
    colorRow.layer.cornerRadius = 12;
    colorRow.backgroundColor = card;
    [colorRow addSubview:[self labelWithText:@"Màu nhấn" frame:CGRectMake(12, 8, 180, 22) fontSize:15 bold:YES]];
    NSArray<UIColor *> *swatches = @[
        [UIColor colorWithRed:240.0 / 255.0 green:68.0 / 255.0 blue:29.0 / 255.0 alpha:1],
        [UIColor colorWithRed:0.18 green:0.78 blue:0.95 alpha:1],
        [UIColor colorWithRed:0.66 green:0.42 blue:0.98 alpha:1],
        [UIColor colorWithRed:0.30 green:0.86 blue:0.52 alpha:1],
        [UIColor colorWithRed:1.0 green:0.70 blue:0.22 alpha:1]
    ];
    for (NSInteger index = 0; index < swatches.count; index++) {
        UIButton *swatch = [UIButton buttonWithType:UIButtonTypeCustom];
        swatch.frame = CGRectMake(12 + index * 48, 38, 34, 26);
        swatch.tag = index;
        swatch.layer.cornerRadius = 13;
        swatch.backgroundColor = swatches[index];
        swatch.layer.borderWidth = index == hoAccentColorIndex ? 3.0 : 0.5;
        swatch.layer.borderColor = index == hoAccentColorIndex ? [self textColor].CGColor : UIColor.clearColor.CGColor;
        [swatch addTarget:self action:@selector(selectColor:) forControlEvents:UIControlEventTouchUpInside];
        [colorRow addSubview:swatch];
    }
    [view addSubview:colorRow];

    UIView *alphaRow = [[UIView alloc] initWithFrame:CGRectMake(x, 164, fullWidth, 82)];
    alphaRow.layer.cornerRadius = 12;
    alphaRow.backgroundColor = card;
    [alphaRow addSubview:[self labelWithText:@"Độ trong suốt menu" frame:CGRectMake(12, 8, 180, 22) fontSize:15 bold:YES]];
    UILabel *alphaValue = [self labelWithText:[NSString stringWithFormat:@"%.2f", hoMenuAlpha] frame:CGRectMake(fullWidth - 74, 8, 62, 22) fontSize:13 bold:YES];
    alphaValue.tag = HO_ALPHA_LABEL_TAG;
    [alphaRow addSubview:alphaValue];
    UISlider *alphaSlider = [[UISlider alloc] initWithFrame:CGRectMake(12, 42, fullWidth - 24, 24)];
    alphaSlider.minimumValue = 0.0;
    alphaSlider.maximumValue = 1.0;
    alphaSlider.value = hoMenuAlpha;
    alphaSlider.tintColor = accent;
    [alphaSlider addTarget:self action:@selector(alphaChanged:) forControlEvents:UIControlEventValueChanged];
    [alphaRow addSubview:alphaSlider];
    [view addSubview:alphaRow];

    UIView *languageRow = [[UIView alloc] initWithFrame:CGRectMake(x, 258, fullWidth, 64)];
    languageRow.layer.cornerRadius = 12;
    languageRow.backgroundColor = card;
    [languageRow addSubview:[self labelWithText:@"Ngôn ngữ" frame:CGRectMake(12, 20, 120, 24) fontSize:15 bold:YES]];
    NSString *languageTitle = hoLanguage == 1 ? @"English ▾" : hoLanguage == 2 ? @"Tiếng Trung ▾" : @"Tiếng Việt ▾";
    UIButton *languageButton = [self buttonWithTitle:languageTitle frame:CGRectMake(fullWidth - 150, 14, 138, 36) action:@selector(languageTapped) target:self];
    languageButton.titleLabel.font = [UIFont systemFontOfSize:13];
    [languageRow addSubview:languageButton];
    [view addSubview:languageRow];

    UIView *themeRow = [[UIView alloc] initWithFrame:CGRectMake(x, 334, fullWidth, 64)];
    themeRow.layer.cornerRadius = 12;
    themeRow.backgroundColor = card;
    [themeRow addSubview:[self labelWithText:@"Giao diện" frame:CGRectMake(12, 20, 120, 24) fontSize:15 bold:YES]];
    [themeRow addSubview:[self buttonWithTitle:@"Dark" frame:CGRectMake(fullWidth - 150, 14, 66, 36) action:@selector(useDarkTheme) target:self]];
    [themeRow addSubview:[self buttonWithTitle:@"Light" frame:CGRectMake(fullWidth - 78, 14, 66, 36) action:@selector(useLightTheme) target:self]];
    [view addSubview:themeRow];
    [view addSubview:[self buttonWithTitle:@"Reset zoom" frame:CGRectMake(x, 410, fullWidth, 42) action:@selector(resetZoom) target:self]];
}

+ (void)buildAccountPageInView:(UIScrollView *)view accent:(UIColor *)accent card:(UIColor *)card {
    CGFloat x = 10;
    CGFloat fullWidth = view.bounds.size.width - 20;
    NSDictionary *info = NSBundle.mainBundle.infoDictionary;
    NSString *bundle = HOStringValue(info[@"CFBundleIdentifier"]);
    NSString *version = HOStringValue(info[@"CFBundleShortVersionString"]);
    NSString *build = HOStringValue(info[@"CFBundleVersion"]);
    NSString *device = [NSString stringWithFormat:@"%@ · iOS %@", UIDevice.currentDevice.model, UIDevice.currentDevice.systemVersion];
    NSString *jailbreak = HOJailbreakDetected() ? @"YES" : @"NO";
    NSArray<NSArray<NSString *> *> *cards = @[
        @[@"DEVICE", device],
        @[@"UUID", HOFakeUUIDString()],
        @[@"APP", [NSString stringWithFormat:@"%@ %@(%@)", bundle, version, build]],
        @[@"HOOK", [NSString stringWithFormat:@"%@ · FENIX", jailbreak]],
        @[@"IP", HOLocalIP()],
        @[@"TOKEN", HOMaskedStoredToken()]
    ];
    CGFloat cardWidth = (fullWidth - 8) / 2;
    for (NSInteger index = 0; index < cards.count; index++) {
        UIView *item = [[UIView alloc] initWithFrame:CGRectMake(x + (index % 2) * (cardWidth + 8), (index / 2) * 72, cardWidth, 64)];
        item.layer.cornerRadius = 10;
        item.backgroundColor = card;
        [item addSubview:[self labelWithText:cards[index][0] frame:CGRectMake(8, 4, cardWidth - 16, 14) fontSize:10 bold:YES]];
        UILabel *value = [self labelWithText:cards[index][1] frame:CGRectMake(8, 22, cardWidth - 16, 34) fontSize:11 bold:NO];
        value.numberOfLines = 2;
        value.lineBreakMode = NSLineBreakByTruncatingMiddle;
        [item addSubview:value];
        [view addSubview:item];
    }
    [view addSubview:[self labelWithText:@"Cấu hình AI" frame:CGRectMake(x, 224, fullWidth, 22) fontSize:15 bold:YES]];
    UITextField *endpoint = [self textFieldWithPlaceholder:@"API endpoint" frame:CGRectMake(x, 252, fullWidth, 30) tag:HO_ENDPOINT_FIELD_TAG secure:NO];
    endpoint.text = hoAIEndpoint;
    [view addSubview:endpoint];
    UITextField *model = [self textFieldWithPlaceholder:@"Model" frame:CGRectMake(x, 290, cardWidth, 30) tag:HO_MODEL_FIELD_TAG secure:NO];
    model.text = hoAIModel;
    [view addSubview:model];
    UITextField *key = [self textFieldWithPlaceholder:@"Key" frame:CGRectMake(x + cardWidth + 8, 290, cardWidth, 30) tag:HO_KEY_FIELD_TAG secure:YES];
    key.text = hoAIKey;
    [view addSubview:key];
    NSArray<NSString *> *actions = @[@"Giải câu hỏi", @"Danh sách bài", @"Min", @"Zoom"];
    NSArray<NSString *> *selectors = @[@"solveQuestion", @"showQuestionList", @"minimize", @"resetZoom"];
    for (NSInteger index = 0; index < actions.count; index++) {
        UIButton *button = [self buttonWithTitle:actions[index] frame:CGRectMake(x + (index % 2) * (cardWidth + 8), 334 + (index / 2) * 50, cardWidth, 42) action:NSSelectorFromString(selectors[index]) target:self];
        button.titleLabel.font = [UIFont boldSystemFontOfSize:12];
        button.titleLabel.numberOfLines = 2;
        [view addSubview:button];
    }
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
    UIColor *off = hoTheme == 0 ? [UIColor colorWithWhite:0.22 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    [UIView animateWithDuration:0.10 animations:^{
        sender.alpha = 0.15;
    } completion:^(BOOL finished) {
        sender.backgroundColor = next ? accent : off;
        sender.layer.borderColor = next ? accent.CGColor : UIColor.clearColor.CGColor;
        [UIView animateWithDuration:0.10 animations:^{
            sender.alpha = 1.0;
        } completion:nil];
    }];
}

+ (void)switchTab:(NSInteger)tab {
    hoTab = tab;
    if (tab <= 2) {
        hoExpandedGroup = tab + 1;
    }
    if (hoMenuWindow && !hoMenuWindow.hidden && !hoIconVisible) {
        [self redraw];
        return;
    }
    [self show];
}

+ (void)switchTabButton:(UIButton *)button {
    [self switchTab:button.tag];
}

+ (void)toggleAllParent {
    BOOL allOn = YES;
    for (NSInteger index = 0; index < HOToggleCount; index++) {
        if (!HOUnblocked((HOToggle)index)) {
            allOn = NO;
            break;
        }
    }
    if (allOn) {
        [self allOff];
    } else {
        [self allOn];
    }
}

+ (void)expandFunctions {
    hoExpandedGroup = hoExpandedGroup == 1 ? 0 : 1;
    [self redrawIfVisible];
}

+ (void)expandAI {
    hoExpandedGroup = hoExpandedGroup == 4 ? 0 : 4;
    [self redrawIfVisible];
}

+ (void)expandGroupButton:(UIButton *)button {
    hoExpandedGroup = hoExpandedGroup == button.tag ? 0 : button.tag;
    [self redrawIfVisible];
}

+ (void)openAIConfig {
    [self switchTab:4];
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
    [self switchTab:3];
}

+ (void)showAccount {
    HOEnsureAIHandler();
    [self switchTab:4];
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
        if (hoQuestionSets.count == 0) {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"FENIXCHEAT" message:HOLocalized(@"Chưa thấy API danh sách bài. Vào bài/thi để app tải danh sách rồi mở lại menu.", @"No exam list captured yet. Open an exam screen so the app loads its list, then reopen the menu.", @"尚未捕获题目列表。请先打开考试页面加载列表。") preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:HOLocalized(@"Đóng", @"Close", @"关闭") style:UIAlertActionStyleCancel handler:nil]];
            [controller presentViewController:alert animated:YES completion:nil];
            return;
        }
        UIAlertController *sheet = [UIAlertController alertControllerWithTitle:HOLocalized(@"Chọn bài cần làm", @"Choose an exam", @"选择题目") message:[NSString stringWithFormat:@"%lu bài đã lọc", (unsigned long)hoQuestionSets.count] preferredStyle:UIAlertControllerStyleActionSheet];
        NSInteger limit = MIN((NSInteger)hoQuestionSets.count, 12);
        for (NSInteger index = 0; index < limit; index++) {
            NSDictionary *entry = hoQuestionSets[(NSUInteger)index];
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
        [controller presentViewController:sheet animated:YES completion:nil];
    });
}

+ (void)configChanged:(UITextField *)field {
    NSString *text = field.text ?: @"";
    switch (field.tag) {
        case HO_ENDPOINT_FIELD_TAG:
            hoAIEndpoint = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
            break;
        case HO_MODEL_FIELD_TAG:
            hoAIModel = text.length > 0 ? text : @"gpt-4o-mini";
            break;
        case HO_KEY_FIELD_TAG:
            hoAIKey = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
            break;
        default:
            break;
    }
    HOSaveAIConfig();
}

+ (void)copyAIResult {
    if (hoAIResult.length > 0) {
        [UIPasteboard generalPasteboard].string = hoAIResult;
    }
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
    hoMenuWindow.alpha = hoMenuAlpha;
    UILabel *value = (UILabel *)[hoMenuWindow viewWithTag:HO_ALPHA_LABEL_TAG];
    value.text = [NSString stringWithFormat:@"%.2f", hoMenuAlpha];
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
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Ngôn ngữ" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray<NSString *> *titles = @[@"Tiếng Việt", @"English", @"Tiếng Trung"];
    for (NSInteger index = 0; index < titles.count; index++) {
        [sheet addAction:[UIAlertAction actionWithTitle:titles[index] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            hoLanguage = index;
            [HOMenu redrawIfVisible];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Đóng" style:UIAlertActionStyleCancel handler:nil]];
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
    hoMenuWindow.alpha = hoMenuAlpha;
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
    [UIView animateWithDuration:0.42 delay:0 usingSpringWithDamping:0.82 initialSpringVelocity:0.12 options:UIViewAnimationOptionCurveEaseInOut animations:^{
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
        [UIView animateWithDuration:0.5 delay:0 usingSpringWithDamping:0.62 initialSpringVelocity:0.2 options:UIViewAnimationOptionAllowUserInteraction animations:^{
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
