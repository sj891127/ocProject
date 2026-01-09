//
//  AppDelegate.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "AppDelegate.h"
#import "UIStructHelper.h"
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "LogConst.h"
#import <Bugly/Bugly.h>
#import <UMShare/UMShare.h>
#import <UMCommon/UMCommon.h>
#import <GTSDK/GeTuiSdk.h>
#import <UserNotifications/UserNotifications.h>
#import "MKPlatformRouterImp.h"
#import "MKFlutterMethodChannelHandler.h"
#import "MKFlutterEventChannelStreamHandler.h"
#import "MKFlutterConstants.h"
#import "MKRequestManager.h"

@interface AppDelegate ()<GeTuiSdkDelegate,UNUserNotificationCenterDelegate>
@property (nonatomic, strong) MKFlutterEventChannelStreamHandler    *eventHandler;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [self setUI];
    [self setKeyBoard];
    [self setBugly];
    [self setGeTui];
    [self setShareSettings];
    [self setSharePlatforms];
    [self setupFlutter];
    [self setUpNetWork];
    return YES;
}

- (void)setUpNetWork {
    [[MKRequestManager sharedInstance] configEviroment:EnvironmentDev];
}

- (void)setupFlutter {
    MKPlatformRouterImp *router = [MKPlatformRouterImp new];
    [FlutterBoostPlugin.sharedInstance startFlutterWithPlatform:router
                                                        onStart:^(FlutterEngine *engine) {
        // 注册MethodChannel，监听flutter侧的调用
        FlutterMethodChannel *flutterMethodChannel = [FlutterMethodChannel methodChannelWithName:MKFlutterChannelName_FlutterToNative binaryMessenger:engine.binaryMessenger];
        self.flutterMethodChannel = flutterMethodChannel;
        [flutterMethodChannel setMethodCallHandler:^(FlutterMethodCall * _Nonnull call, FlutterResult  _Nonnull result) {
            [MKFlutterMethodChannelHandler handlerMethod:call
                                                  result:result];
        }];
        
        // 注册EventChannel，调用flutter
        FlutterEventChannel *flutterEventChannel = [FlutterEventChannel eventChannelWithName:MKFlutterChannelName_NativeToFlutter binaryMessenger:engine.binaryMessenger];
        self.eventHandler = [[MKFlutterEventChannelStreamHandler alloc] init];
        [flutterEventChannel setStreamHandler:self.eventHandler];
    }];
}

- (void)setGeTui{
    [GeTuiSdk startSdkWithAppId:@"" appKey:@"" appSecret:@"" delegate:self];
    [self registerAPNs];
    [UIApplication sharedApplication].applicationIconBadgeNumber = 0;
    [GeTuiSdk resetBadge];
}

- (void)registerAPNs{
    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
    center.delegate = self;
    [center requestAuthorizationWithOptions:(UNAuthorizationOptionSound | UNAuthorizationOptionAlert | UNAuthorizationOptionBadge) completionHandler:^(BOOL granted, NSError * _Nullable error){
        if(!error ){
            dispatch_async(dispatch_get_main_queue(), ^{
                [[UIApplication sharedApplication] registerForRemoteNotifications];
            });
        }
    }];
}

-(void)userNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions options))completionHandler {
    completionHandler(UNNotificationPresentationOptionBadge | UNNotificationPresentationOptionSound | UNNotificationPresentationOptionAlert);
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void (^)(void))completionHandler{
    NSDictionary *userInfo = response.notification.request.content.userInfo;
    NSDictionary *aps = userInfo[@"aps"];
    NSString *category = aps[@"category"];
    if (category.length == 0) return;
    if (userInfo) {
        NSData *jsonData = [(NSString *)category dataUsingEncoding:NSUTF8StringEncoding];
        NSError* error = nil;
        NSDictionary *result = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
        NSLog(@"result===%@",result);
    }
    completionHandler();
}

- (void)GeTuiSdkDidReceiveSlience:(NSDictionary *)userInfo fromGetui:(BOOL)fromGetui offLine:(BOOL)offLine appId:(NSString *)appId taskId:(NSString *)taskId msgId:(NSString *)msgId fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler{
    NSLog(@"result===%@",userInfo);
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken{
    if (![deviceToken isKindOfClass:[NSData class]]) return;
    NSString *token = nil;
    if (@available(iOS 13.0, *)) {
        if (![deviceToken isKindOfClass:[NSData class]]) return;
        const unsigned *tokenBytes = [deviceToken bytes];
        token = [NSString stringWithFormat:@"%08x%08x%08x%08x%08x%08x%08x%08x",
                 ntohl(tokenBytes[0]), ntohl(tokenBytes[1]), ntohl(tokenBytes[2]),
                 ntohl(tokenBytes[3]), ntohl(tokenBytes[4]), ntohl(tokenBytes[5]),
                 ntohl(tokenBytes[6]), ntohl(tokenBytes[7])];
        
    }else{
        token = [[deviceToken description] stringByTrimmingCharactersInSet:[
                                                                            NSCharacterSet characterSetWithCharactersInString:@"<>"]];
    }
    token = [token stringByReplacingOccurrencesOfString:@" " withString:@""];
    NSLog(@"[DeviceToken Success]:%@", token);
    [GeTuiSdk registerRemoteNotification:UNAuthorizationOptionBadge|UNAuthorizationOptionAlert|UNAuthorizationOptionSound];
}

-(void)GeTuiSdkDidRegisterClient:(NSString *)clientId{
    [[NSUserDefaults standardUserDefaults] setValue:[NSString stringWithFormat:@"%@",clientId] forKey:@"iOSclientId"];
}

- (void)setUI {
    if (@available(iOS 11.0, *)){
        UITableView.appearance.estimatedRowHeight = 0;
        UITableView.appearance.estimatedSectionFooterHeight = 0;
        UITableView.appearance.estimatedSectionHeaderHeight = 0;
    }
    [[UIButton appearance] setExclusiveTouch:YES];
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [UIStructHelper sharedInstance].rootController;
    [self.window makeKeyAndVisible];
}

- (void)setKeyBoard{
    [IQKeyboardManager sharedManager].enable = YES;
    [[IQKeyboardManager sharedManager] setShouldResignOnTouchOutside:YES];
    [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
}

- (void)setDDLog{
    [DDLog addLogger:[DDOSLogger sharedInstance]];
    DDFileLogger *fileLogger = [[DDFileLogger alloc] init];
    fileLogger.rollingFrequency = 60 * 60 * 24;
    fileLogger.logFileManager.maximumNumberOfLogFiles = 7;
    [DDLog addLogger:fileLogger];
}

- (void)setBugly{
    [Bugly startWithAppId:@""];
}

- (void)setShareSettings{
    [UMConfigure initWithAppkey:@"" channel:@"App Store"];
    [UMSocialGlobal shareInstance].universalLinkDic = @{@(UMSocialPlatformType_WechatSession):@"",@(UMSocialPlatformType_WechatTimeLine):@""};
}

- (void)setSharePlatforms{
    [[UMSocialManager defaultManager] setPlaform:UMSocialPlatformType_WechatSession appKey:@"" appSecret:@"" redirectURL:@"http://mobile.umeng.com/social"];
}

@end
