//
//  RunLoopViewController.m
//  iOSProject
//
//  Created by shenjie on 2021/5/26.
//

#import "RunLoopViewController.h"

@interface RunLoopViewController ()<UITableViewDelegate,UITableViewDataSource>
@property(nonatomic,strong) NSTimer *timer;
@property(nonatomic,assign) CFRunLoopObserverRef mainObserver;
@end

@implementation RunLoopViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self isNavigationShow:YES];
    self.title = @"runLoop";
    self.view.backgroundColor = [UIColor whiteColor];
    UITableView *tableview = [[UITableView alloc]initWithFrame:CGRectMake(0, TopBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT - TopBarHeight)];
    tableview.delegate = self;
    tableview.dataSource = self;
    [self.view addSubview:tableview];
    
}

- (void)viewWillAppear:(BOOL)animated{
    self.tabBarController.tabBar.hidden = YES;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 2;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString *mycell = @"mycell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:mycell];
    if (cell == nil) {
        cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:mycell];
    }
    cell.textLabel.text = @"123";
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 80;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [self addMainObserver];
}

// 添加主线程runloop监听者
- (void)addMainObserver{
    CFRunLoopObserverContext context = {
        0,
        (__bridge void *)(self),
        &CFRetain,
        &CFRelease,
        NULL
    };
    self.mainObserver = CFRunLoopObserverCreate(NULL, kCFRunLoopAllActivities, YES, 0, &callBack, &context);
    CFRunLoopAddObserver(CFRunLoopGetCurrent(), self.mainObserver, kCFRunLoopDefaultMode);
    self.timer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer * _Nonnull timer) {
        NSLog(@"log====主线程timer时间到");
    }];
    
}

void callBack(CFRunLoopObserverRef observer, CFRunLoopActivity activity, void *info){
    switch (activity) {
        case kCFRunLoopEntry:
            NSLog(@"log====主线程进入kCFRunLoopEntry");
            break;
            
        case kCFRunLoopBeforeTimers:
            NSLog(@"log====主线程即将处理Timer事件");
            break;
            
        case kCFRunLoopBeforeSources:
            NSLog(@"log====主线程即将处理Source事件");
            break;
            
        case kCFRunLoopBeforeWaiting:
            NSLog(@"log====主线程即将休眠");
            break;
            
        case kCFRunLoopAfterWaiting:
            NSLog(@"log====主线程被唤醒");
            break;
            
        case kCFRunLoopExit:
            NSLog(@"log====主线程退出RunLoop");
            break;
            
        default:
            break;
    }
}

- (void)dealloc{
    NSLog(@"页面销毁掉了");
    if (self.timer) {
        [self.timer invalidate];
        self.timer = nil;
    }
    if (self.mainObserver) {
        CFRunLoopRemoveObserver(CFRunLoopGetCurrent(), self.mainObserver, kCFRunLoopCommonModes);
        CFRelease(self.mainObserver);
    }
}

@end

