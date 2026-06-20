#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static BOOL WCFix27LoginQRIsIOS27OrNewer(void) {
    NSString *version = [UIDevice currentDevice].systemVersion ?: @"0";
    return [version compare:@"27.0" options:NSNumericSearch] != NSOrderedAscending;
}

static id WCFix27LoginQRObjectIvar(id object, const char *name) {
    Ivar ivar = object ? class_getInstanceVariable([object class], name) : nil;
    return ivar ? object_getIvar(object, ivar) : nil;
}

static UIImage *WCFix27LoginQRImageWithWhiteBackground(UIImage *image) {
    if (!image || image.size.width <= 0.0 || image.size.height <= 0.0) return image;

    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat defaultFormat];
    format.scale = image.scale > 0.0 ? image.scale : [UIScreen mainScreen].scale;
    format.opaque = YES;

    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:image.size format:format];
    UIImage *rendered = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        CGRect rect = CGRectMake(0.0, 0.0, image.size.width, image.size.height);
        [[UIColor whiteColor] setFill];
        [context fillRect:rect];
        [image drawInRect:rect];
    }];
    return [rendered imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
}

static void WCFix27LoginQRApplyFix(id controller, UIImage *image) {
    UIImageView *qrCodeImgView = WCFix27LoginQRObjectIvar(controller, "_qrCodeImgView");
    UIView *qrCodeFrameView = WCFix27LoginQRObjectIvar(controller, "_qrCodeFrameView");
    UIView *scanQRCodeView = WCFix27LoginQRObjectIvar(controller, "_scanQRCodeView");
    UIView *loadingView = WCFix27LoginQRObjectIvar(controller, "_loadingView");

    UIImage *fixedImage = WCFix27LoginQRImageWithWhiteBackground(image);
    if (qrCodeImgView && fixedImage) {
        qrCodeImgView.image = fixedImage;
        qrCodeImgView.backgroundColor = UIColor.whiteColor;
        qrCodeImgView.opaque = YES;
        qrCodeImgView.hidden = NO;
        qrCodeImgView.alpha = 1.0;
        qrCodeImgView.contentMode = UIViewContentModeScaleAspectFit;
        qrCodeImgView.layer.magnificationFilter = kCAFilterNearest;
        qrCodeImgView.layer.minificationFilter = kCAFilterNearest;
    }

    if (qrCodeFrameView) {
        qrCodeFrameView.backgroundColor = UIColor.whiteColor;
        qrCodeFrameView.opaque = YES;
        qrCodeFrameView.hidden = NO;
        qrCodeFrameView.alpha = 1.0;
        if (qrCodeImgView) [qrCodeFrameView bringSubviewToFront:qrCodeImgView];
    }

    if (scanQRCodeView) {
        scanQRCodeView.hidden = NO;
        scanQRCodeView.alpha = 1.0;
        if (qrCodeFrameView) [scanQRCodeView bringSubviewToFront:qrCodeFrameView];
    }

    loadingView.hidden = YES;
}

%hook WCAccountLoginByQRCodeViewController

- (void)onGetQRCodeImg:(UIImage *)image {
    %orig;
    if (WCFix27LoginQRIsIOS27OrNewer()) {
        WCFix27LoginQRApplyFix(self, image);
    }
}

%end
