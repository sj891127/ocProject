//
//  ImagePickerImpl.m
//  iOSMain
//
//  Created by shenjie on 2020/11/26.
//

#import "MKImagePickerImpl.h"
#import <CoreServices/CoreServices.h>

@implementation MKImagePickerImpl
- (instancetype)init {
    if (self = [super init]) {
        
    }
    return self;
}

#pragma mark - UIImagePickerControllerDelegate
- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey, id> *)info {
    NSString *type = [info objectForKey:UIImagePickerControllerMediaType];
    UIImage *image = nil;
    NSURL *videoPath = nil;
    if ([type isEqualToString:(NSString*)kUTTypeImage]) {
        image = [info objectForKey:UIImagePickerControllerOriginalImage];
    } else if ([type isEqualToString:(NSString*)kUTTypeMovie]
               || [type isEqualToString:(NSString*)kUTTypeVideo]) {
        videoPath = [info objectForKey:UIImagePickerControllerMediaURL];
    }
    if (image) {
        if ([self.delegate respondsToSelector:@selector(imageDidSelected:imagePicker:)]) {
            [self.delegate imageDidSelected:[self imageWithRightOrientation:image] imagePicker:picker];
        }
    } else if (videoPath) {
        if ([self.delegate respondsToSelector:@selector(videoDidSelected:imagePicker:)]) {
            [self.delegate videoDidSelected:videoPath  imagePicker:picker];
        }
    }
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - TZImagePickerControllerDelegate
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto {
    @weakify(self)
    [picker dismissViewControllerAnimated:YES
                               completion:^{
        @strongify(self)
        if (isSelectOriginalPhoto) {
            [[TZImageManager manager] getOriginalPhotoWithAsset:assets.firstObject newCompletion:^(UIImage *photo, NSDictionary *info, BOOL isDegraded) {
                if (!isDegraded && [self.delegate respondsToSelector:@selector(imageDidSelected:imagePicker:)]) {
                    [self.delegate imageDidSelected:[self imageWithRightOrientation:photo] imagePicker:picker];
                }
            }];
        } else {
            if ([self.delegate respondsToSelector:@selector(imageDidSelected:imagePicker:)]) {
                [self.delegate imageDidSelected:[self imageWithRightOrientation:photos.firstObject] imagePicker:picker];
            }
        }
    }];
}

- (void)tz_imagePickerControllerDidCancel:(TZImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES
                               completion:nil];
}

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(PHAsset *)asset {
    [[TZImageManager manager] getVideoWithAsset:asset
                                     completion:^(AVPlayerItem *playerItem, NSDictionary *info) {
        NSURL *videoPath = [(AVURLAsset *)playerItem.asset URL];
        if ([self.delegate respondsToSelector:@selector(videoDidSelected:imagePicker:)]) {
            [self.delegate videoDidSelected:videoPath imagePicker:picker];
        }
    }];
}


- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingGifImage:(UIImage *)animatedImage sourceAssets:(PHAsset *)asset {
    [picker dismissViewControllerAnimated:YES
                               completion:nil];
}

#pragma mark __________Data__________
- (UIImage *)imageWithRightOrientation:(UIImage *)aImage {
    
    // No-op if the orientation is already correct
    if (aImage.imageOrientation == UIImageOrientationUp)
        return aImage;
    
    // We need to calculate the proper transformation to make the image upright.
    // We do it in 2 steps: Rotate if Left/Right/Down, and then flip if Mirrored.
    CGAffineTransform transform = CGAffineTransformIdentity;
    
    switch (aImage.imageOrientation) {
        case UIImageOrientationDown:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.width, aImage.size.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.width, 0);
            transform = CGAffineTransformRotate(transform, M_PI_2);
            break;
            
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, 0, aImage.size.height);
            transform = CGAffineTransformRotate(transform, -M_PI_2);
            break;
        default:
            break;
    }
    
    switch (aImage.imageOrientation) {
        case UIImageOrientationUpMirrored:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.width, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
            
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.height, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
        default:
            break;
    }
    
    // Now we draw the underlying CGImage into a new context, applying the transform
    // calculated above.
    CGContextRef ctx = CGBitmapContextCreate(NULL, aImage.size.width, aImage.size.height,
                                             CGImageGetBitsPerComponent(aImage.CGImage), 0,
                                             CGImageGetColorSpace(aImage.CGImage),
                                             CGImageGetBitmapInfo(aImage.CGImage));
    CGContextConcatCTM(ctx, transform);
    switch (aImage.imageOrientation) {
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            // Grr...
            CGContextDrawImage(ctx, CGRectMake(0,0,aImage.size.height,aImage.size.width), aImage.CGImage);
            break;
            
        default:
            CGContextDrawImage(ctx, CGRectMake(0,0,aImage.size.width,aImage.size.height), aImage.CGImage);
            break;
    }
    
    // And now we just create a new UIImage from the drawing context
    CGImageRef cgimg = CGBitmapContextCreateImage(ctx);
    UIImage *img = [UIImage imageWithCGImage:cgimg];
    CGContextRelease(ctx);
    CGImageRelease(cgimg);
    return img;
}

@end
