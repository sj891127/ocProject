//
//  ImagePickerImpl.h
//  iOSMain
//
//  Created by shenjie on 2020/11/26.
//

#import <Foundation/Foundation.h>
#import <TZImagePickerController/TZImagePickerController.h>

NS_ASSUME_NONNULL_BEGIN
@protocol MKImagePickerDelegate <NSObject>
@required
- (void)imageDidSelected:(UIImage *)image imagePicker:(__kindof UIViewController *)imagePicer;
- (void)videoDidSelected:(NSURL *)videoPath imagePicker:(__kindof UIViewController *)imagePicer;
@end
@interface MKImagePickerImpl : NSObject<UINavigationControllerDelegate, UIImagePickerControllerDelegate, TZImagePickerControllerDelegate>
@property (nonatomic, weak) id<MKImagePickerDelegate> delegate;

- (instancetype)init;

@end

NS_ASSUME_NONNULL_END
