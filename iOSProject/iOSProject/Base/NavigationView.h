//
//  NavigationView.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NavigationView : UIView
@property (nonatomic, strong) UIButton *backButton;

@property (nonatomic, strong) UILabel *titleLabel;

@property (nonatomic, strong) UIButton *rightButton;

@property (nonatomic, strong) UIView *bottomLine;
@end

NS_ASSUME_NONNULL_END
