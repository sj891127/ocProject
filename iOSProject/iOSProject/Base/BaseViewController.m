//
//  BasicViewController.m
//  iOSBasic
//
//  Created by shenjie on 2020/11/4.
//

#import "BaseViewController.h"

@interface BaseViewController ()

@end

@implementation BaseViewController
@synthesize title = _title;
- (void)viewDidLoad {
    [super viewDidLoad];
    if (self.navigationController) {
        [self.navigationController setNavigationBarHidden:YES animated:NO];
    }
    self.view.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.statusBar];
    [self.view addSubview:self.navigationBar];
    [self.statusBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.mas_equalTo(self.view);
        make.height.mas_equalTo([UIApplication sharedApplication].statusBarFrame.size.height);
    }];
    [self.navigationBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.statusBar.mas_bottom);
        make.left.right.mas_equalTo(self.view);
        make.height.mas_equalTo(44.0f);
    }];
    [self.navigationBar.backButton addTarget:self action:@selector(backButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.navigationController.viewControllers.count == 1) {
        [self isBackButtonShow:NO];
    }
}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];
    [self.view bringSubviewToFront:self.statusBar];
    [self.view bringSubviewToFront:self.navigationBar];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}


//MARK: - 导航栏 navigation view
- (NavigationView *)navigationBar {
    if (!_navigationBar) {
        _navigationBar = [[NavigationView alloc] init];
    }
    return _navigationBar;
}

// 是否显示导航
- (void)isNavigationShow:(BOOL)show {
    self.navigationBar.hidden = !show;
    self.statusBar.hidden = !show;
}

// 返回按钮是否显示
- (void)isBackButtonShow:(BOOL)show {
    if (show) {
        self.navigationBar.backButton.hidden = NO;
    } else {
        self.navigationBar.backButton.hidden = YES;
    }
}

- (void)setTitle:(NSString *)title {
    _title = title;
    self.navigationBar.titleLabel.text = _title;
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    if (@available(iOS 13.0, *)) {
        return UIStatusBarStyleDarkContent;
    } else {
        return UIStatusBarStyleDefault;
    }
}

- (BOOL)prefersStatusBarHidden {
    return NO;
}

- (StatusView *)statusBar {
    if (!_statusBar) {
        _statusBar = [[StatusView alloc] init];
    }
    return _statusBar;
}

- (void)backButtonClicked:(UIButton *)sender {
    if (self.navigationController) {
        if (self.navigationController.presentingViewController && self.navigationController.viewControllers.count==1) {
            [self.navigationController dismissViewControllerAnimated:YES completion:nil];
        } else {
            [self.navigationController popViewControllerAnimated:YES];
        }
    } else if (self.presentingViewController) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

- (void)willMoveToParentViewController:(UIViewController*)parent{
    [super willMoveToParentViewController:parent];
    NSLog(@"%s,%@",__FUNCTION__,parent);
}

- (void)didMoveToParentViewController:(UIViewController*)parent{
    [super didMoveToParentViewController:parent];
    NSLog(@"%s,%@",__FUNCTION__,parent);
    if(!parent){
        NSLog(@"页面pop成功了");
    }
}

@end
