//
//  AppDelegate.m
//  JPPhotoViewer
//
//  Created by junpeiwada on 2016/05/10.
//  Copyright © 2016年 soneru. All rights reserved.
//

#import "AppDelegate.h"
#import "JPPasscodeViewController.h"
#import "JPPhotoModel.h"

@interface AppDelegate ()<JPPasscodeViewControllerDelegate>
@end

@implementation AppDelegate

- (UIWindow *)keyWindow {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive &&
            [scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) return window;
            }
            return windowScene.windows.firstObject;
        }
    }
    return nil;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    BOOL usePasscode = [[NSUserDefaults standardUserDefaults] boolForKey:@"useLock"];
    if (!usePasscode) {
        self.isPassCodeViewPassed = YES;
    }
    return YES;
}

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options API_AVAILABLE(ios(13.0)) {
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}

- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions API_AVAILABLE(ios(13.0)) {
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    if ([url isFileURL]) {
        if ([[url pathExtension] isEqualToString:@"jpg"]) {
            NSData *data = [NSData dataWithContentsOfURL:url];
            NSString *filename = [url lastPathComponent];
            NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
            NSError *error = nil;
            NSString *impPath = [NSString stringWithFormat:@"%@/Imports", [paths objectAtIndex:0]];
            [[NSFileManager defaultManager] createDirectoryAtPath:impPath withIntermediateDirectories:YES attributes:nil error:&error];
            NSString *savePath = [NSString stringWithFormat:@"%@/Imports/%@", [paths objectAtIndex:0], filename];

            if ([data writeToFile:savePath atomically:YES]) {
                if ([[NSFileManager defaultManager] fileExistsAtPath:[url path]]) {
                    [[NSFileManager defaultManager] removeItemAtPath:[url path] error:&error];
                }
                [JPPhotoModel removeIndex:@"Imports"];
            }
        }
    }
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    self.isPassCodeViewPassed = NO;
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    self.isPassCodeViewPassed = NO;
    UIWindow *window = [self keyWindow];
    [window.rootViewController dismissViewControllerAnimated:YES completion:nil];

    UIViewController *blankViewController = [UIViewController new];
    blankViewController.view.backgroundColor = [UIColor blackColor];
    [window.rootViewController presentViewController:blankViewController animated:NO completion:NULL];
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    UIWindow *window = [self keyWindow];
    BOOL usePasscode = [[NSUserDefaults standardUserDefaults] boolForKey:@"useLock"];
    if (usePasscode) {
        self.isPassCodeViewShown = YES;
        NSString *passcode = [self loadPassword];
        if (passcode) {
            JPPasscodeViewController *passcodeViewController = [[JPPasscodeViewController alloc] initForAction:JPPasscodeActionEnter];
            passcodeViewController.delegate = self;
            passcodeViewController.passcode = passcode;
            UINavigationController *navi = [[UINavigationController alloc] initWithRootViewController:passcodeViewController];
            [window.rootViewController dismissViewControllerAnimated:NO completion:nil];
            [window.rootViewController presentViewController:navi animated:NO completion:nil];
        } else {
            JPPasscodeViewController *passcodeViewController = [[JPPasscodeViewController alloc] initForAction:JPPasscodeActionSet];
            passcodeViewController.delegate = self;
            UINavigationController *navi = [[UINavigationController alloc] initWithRootViewController:passcodeViewController];
            [window.rootViewController dismissViewControllerAnimated:NO completion:nil];
            [window.rootViewController presentViewController:navi animated:NO completion:nil];
        }
    } else {
        self.isPassCodeViewPassed = YES;
        [window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    }
}

- (void)applicationWillTerminate:(UIApplication *)application {
}

- (void)JPPasscodeViewControllerDidEnterPasscode:(JPPasscodeViewController *)controller {
    self.isPassCodeViewShown = NO;
    self.isPassCodeViewPassed = YES;
    [[self keyWindow].rootViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)JPPasscodeViewControllerDidCancel:(JPPasscodeViewController *)controller {
}

- (void)JPPasscodeViewControllerDidSetPasscode:(JPPasscodeViewController *)controller {
    self.isPassCodeViewShown = NO;
    self.isPassCodeViewPassed = YES;
    [self savePassword:controller.passcode];
    [[self keyWindow].rootViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)savePassword:(NSString *)password {
    [[NSUserDefaults standardUserDefaults] setObject:password forKey:@"JPPhotoViewerP"];
}

- (NSString *)loadPassword {
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"JPPhotoViewerP"];
}

@end
