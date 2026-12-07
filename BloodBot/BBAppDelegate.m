//
//  BBAppDelegate.m
//  BloodBot
//
//  Created by Lee Danilek on 3/5/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "BBAppDelegate.h"

@implementation BBAppDelegate

+ (void)randomize {
    int max = (int)[NSDate timeIntervalSinceReferenceDate]%100;
    for (int i=0; i<max; i++) {
        rand();
    }
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    // Override point for customization after application launch.
    [self.class randomize];
    return YES;
}

@end

@implementation BBSceneDelegate
@end
