//
//  TestViewController.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "TestViewController.h"
#import "MKVideoViewController.h"
#import "MKImagePickerImpl.h"
#import <TZImagePickerController/TZImagePickerController.h>
#import "MKImagePickerManager.h"
#import "RunLoopViewController.h"
#import "TestModel.h"

@interface TestViewController ()<MKImagePickerDelegate,UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) MKImagePickerImpl  *impl;
@property (nonatomic, copy) NSString *text;
@property (nonatomic, strong) NSMutableArray *titleArr;
@end

@implementation TestViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"demo";
    self.titleArr = [[NSMutableArray alloc]initWithObjects:@"openRecord",@"openCamera",@"openSystemLibrary",@"openPhotoLibrary",@"startReuqest",@"runLoop", nil];
    UITableView *tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, TopBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT - TopBarHeight)style:UITableViewStylePlain];
    tableView.delegate = self;
    tableView.dataSource = self;
    [self.view addSubview:tableView];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.titleArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString *myCell =@"myCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:myCell];
    if (cell == nil) {
        cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:myCell];
    }
    cell.textLabel.text = self.titleArr[indexPath.row];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 50;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    switch (indexPath.row) {
        case 0:
            [self openRecord];
            break;
        case 1:
            [self openCamera];
            break;
        case 2:
            [self openSystemLibrary];
            break;
        case 3:
            [self openPhotoLibrary];
            break;
        case 4:
            [self easyKVOClick];
            break;
        case 5:
            [self startReuqest];
            break;
        case 6:
            [self runLoop];
            break;
    }
}

- (MKImagePickerImpl *)impl {
    if (!_impl) {
        _impl = [[MKImagePickerImpl alloc] init];
        _impl.delegate = self;
    }
    return _impl;
}

- (void)openRecord{
    MKVideoViewController *ctrl = [MKVideoViewController new];
    ctrl.HSeconds = 60;//设置可录制最长时间
    ctrl.takeBlock = ^(id item) {
        if ([item isKindOfClass:[NSURL class]]) {
            //视频
            NSURL *videoURL = item;
            NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask, YES);
            NSData *videoData = [NSData dataWithContentsOfURL:videoURL];
            NSString *filePath = [[paths objectAtIndex:0] stringByAppendingPathComponent:@"video.mp4"];
            if (videoData) {
                [videoData writeToFile:filePath atomically:YES];
            }
        } else {
            //图片
            NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask, YES);
            NSString *filePath = [[paths objectAtIndex:0] stringByAppendingPathComponent:[NSString stringWithFormat:@"pic.jpg"]];
            BOOL result = [UIImageJPEGRepresentation(item, 1) writeToFile: filePath atomically:YES];
            NSLog(@"result====%d",result);
        }
    };
    [self.navigationController pushViewController:ctrl animated:YES];
}

- (void)openCamera{
    [MKImagePickerManager showCamera:self.impl completion:^{
        
    }];
}

- (void)openSystemLibrary{
    [MKImagePickerManager showSystemPhotoLibrary:self.impl completion:^{
        
    }];
}

- (void)openPhotoLibrary{
    [MKImagePickerManager showPhotoLibrary:self.impl maxImagesCount:1 videoEnable:NO gifEnable:NO completion:^{
        
    }];
}

- (void)easyKVOClick{
    self.text = @"123";
    
}

- (void)startReuqest{
    [self getMainData:^(BOOL success, id result, NSString *errMsg) {
        
    }];
}

- (void)getMainData:(BussinessCallback)completion {
    [[MKBasicHandler sharedInstance] sendRequest:main_info
                                        postBody:nil
                                 responseDataCls:[TestModel class]
                                      completion:^(TestModel * _Nullable responseObject, NSString * _Nullable errorMeaasge, NSInteger code) {
        if (code == CodeSuccess) {
            if (completion) {
                completion(YES, responseObject, nil);
            }
        } else {
            if (completion) {
                completion(NO, responseObject, errorMeaasge);
            }
        }
    }];
}

- (void)runLoop{
    [MKRouteController openTargetVc:@"RunLoopViewController" parameter:nil from:nil present:NO animated:YES];
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    NSLog(@"willAppear");
    [self.navigationController setNavigationBarHidden:YES animated:NO];
}

- (void)imageDidSelected:(UIImage *)image imagePicker:(__kindof UIViewController *)imagePicer{
    
}

- (void)videoDidSelected:(NSURL *)videoPath imagePicker:(__kindof UIViewController *)imagePicer{
    
}

- (NSString *)tabTitle {
    return @"test";
}

- (UIImage *)tabImage {
    return [UIImage imageNamed:@""];
}

- (UIImage *)tabSelectedImage {
    return [UIImage imageNamed:@""];
}

- (NSString *)tabBadge {
    return nil;
}

- (UIColor *)tabBadgeColor {
    return nil;
}

@end
