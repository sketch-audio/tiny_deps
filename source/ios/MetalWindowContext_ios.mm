/*
 * Copyright 2019 Google Inc.
 *
 * Use of this source code is governed by a BSD-style license that can be
 * found in the LICENSE file.
 */

#include "tools/window/MetalWindowContext.h"
#include "WindowContextFactory_ios.h" // Use ours.

#import <Metal/Metal.h>
#import <UIKit/UIKit.h>

using skwindow::DisplayParams;
using skwindow::IOSWindowInfo;
using skwindow::internal::MetalWindowContext;

@interface MetalView : UIView
@end

@implementation MetalView
+ (Class) layerClass {
    return [CAMetalLayer class];
}
@end

namespace {

class MetalWindowContext_ios : public MetalWindowContext {
public:
    MetalWindowContext_ios(const IOSWindowInfo&, std::unique_ptr<const DisplayParams>);

    ~MetalWindowContext_ios() override;

    bool onInitializeContext() override;
    void onDestroyContext() override;

    void resize(int w, int h) override;

private:
    UIView*    fView;
    MetalView* fMetalView;
};

MetalWindowContext_ios::MetalWindowContext_ios(const IOSWindowInfo& info,
                                               std::unique_ptr<const DisplayParams> params)
        : MetalWindowContext(std::move(params))
        , fView(info.fView) {
    // iOS test apps currently ignore MSAA settings.
    this->initializeContext();
}

MetalWindowContext_ios::~MetalWindowContext_ios() {
    this->destroyContext();
    [fMetalView removeFromSuperview];
    [fMetalView release];
}

bool MetalWindowContext_ios::onInitializeContext() {
    SkASSERT(fView != nil);

    CGRect frameRect = [fView frame];
    fMetalView = [[MetalView alloc] initWithFrame:frameRect];
    fMetalView.multipleTouchEnabled = YES;
    [fView addSubview:fMetalView];

    fMetalLayer = (CAMetalLayer*)fMetalView.layer;
    fMetalLayer.device = fDevice.get();
    fMetalLayer.pixelFormat = MTLPixelFormatBGRA8Unorm;
    //fMetalLayer.drawableSize = frameRect.size;
    fMetalLayer.frame = frameRect;

    CGFloat scale = fView.window.screen.scale ?: [UIScreen mainScreen].scale;
    CGSize pixelSize = CGSizeMake(frameRect.size.width * scale, frameRect.size.height * scale);
    fMetalLayer.drawableSize = pixelSize;
    fMetalLayer.contentsScale = scale;

    fMetalLayer.contentsGravity = kCAGravityTopLeft;

    fWidth = frameRect.size.width;
    fHeight = frameRect.size.height;

    return true;
}

void MetalWindowContext_ios::onDestroyContext() {}

void MetalWindowContext_ios::resize(int w, int h) {
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    
    auto frame = fView.frame; // The parent view should already have been resized.
    fMetalView.frame = frame;
    //fMetalLayer.drawableSize = frame.size;
    fMetalLayer.frame = frame;

    CGFloat scale = fView.window.screen.scale ?: [UIScreen mainScreen].scale;
    CGSize pixelSize = CGSizeMake(frame.size.width * scale, frame.size.height * scale);
    fMetalLayer.drawableSize = pixelSize;
    fMetalLayer.contentsScale = scale;
    
    [CATransaction commit];

    fWidth = pixelSize.width;
    fHeight = pixelSize.height;
}

}  // anonymous namespace

namespace skwindow {

std::unique_ptr<WindowContext> MakeMetalForIOS(const IOSWindowInfo& info,
                                               std::unique_ptr<const DisplayParams> params) {
    std::unique_ptr<WindowContext> ctx(new MetalWindowContext_ios(info, std::move(params)));
    if (!ctx->isValid()) {
        return nullptr;
    }
    return ctx;
}

}  // namespace skwindow
