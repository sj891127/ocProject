//
//  BackButton.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "BackButton.h"

@implementation BackButton

- (CGRect)imageRectForContentRect:(CGRect)contentRect {
    return CGRectMake(-6, (self.bounds.size.height-24)/2.f, 24, 24);
}

@end
