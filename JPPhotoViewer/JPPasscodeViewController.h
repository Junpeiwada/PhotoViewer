//
//  JPPasscodeViewController.h
//  JPPhotoViewer
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, JPPasscodeAction) {
    JPPasscodeActionEnter,
    JPPasscodeActionSet,
};

@class JPPasscodeViewController;

@protocol JPPasscodeViewControllerDelegate <NSObject>
@optional
- (void)JPPasscodeViewControllerDidEnterPasscode:(JPPasscodeViewController *)controller;
- (void)JPPasscodeViewControllerDidSetPasscode:(JPPasscodeViewController *)controller;
- (void)JPPasscodeViewControllerDidCancel:(JPPasscodeViewController *)controller;
@end

@interface JPPasscodeViewController : UIViewController

@property (nonatomic, weak) id<JPPasscodeViewControllerDelegate> delegate;
@property (nonatomic, copy) NSString *passcode;

- (instancetype)initForAction:(JPPasscodeAction)action;

@end
