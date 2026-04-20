//
//  JPPasscodeViewController.m
//  JPPhotoViewer
//

#import "JPPasscodeViewController.h"

static const NSInteger kPasscodeLength = 4;

@interface JPPasscodeViewController ()

@property (nonatomic, assign) JPPasscodeAction action;
@property (nonatomic, copy) NSString *enteredCode;
@property (nonatomic, copy) NSString *firstEnteredCode; // Set モードで1回目入力を保持

@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *messageLabel;
@property (nonatomic, strong) NSMutableArray<UIView *> *dotViews;
@property (nonatomic, strong) UIStackView *dotStackView;
@property (nonatomic, strong) UIView *numpadView;

@end

@implementation JPPasscodeViewController

- (instancetype)initForAction:(JPPasscodeAction)action {
    self = [super init];
    if (self) {
        _action = action;
        _enteredCode = @"";
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0];
    [self setupUI];
    [self updateDots];
}

- (void)setupUI {
    // タイトル
    self.titleLabel = [UILabel new];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightMedium];
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.text = (self.action == JPPasscodeActionEnter) ? @"パスコードを入力" : @"パスコードを設定";
    [self.view addSubview:self.titleLabel];

    // メッセージ（エラー表示用）
    self.messageLabel = [UILabel new];
    self.messageLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.messageLabel.font = [UIFont systemFontOfSize:14];
    self.messageLabel.textColor = [UIColor colorWithRed:1.0 green:0.3 blue:0.3 alpha:1.0];
    self.messageLabel.textAlignment = NSTextAlignmentCenter;
    self.messageLabel.text = @"";
    [self.view addSubview:self.messageLabel];

    // ドット表示
    self.dotStackView = [[UIStackView alloc] init];
    self.dotStackView.translatesAutoresizingMaskIntoConstraints = NO;
    self.dotStackView.axis = UILayoutConstraintAxisHorizontal;
    self.dotStackView.spacing = 20;
    self.dotStackView.alignment = UIStackViewAlignmentCenter;
    [self.view addSubview:self.dotStackView];

    self.dotViews = [NSMutableArray array];
    for (NSInteger i = 0; i < kPasscodeLength; i++) {
        UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 16, 16)];
        dot.layer.cornerRadius = 8;
        dot.layer.borderWidth = 1.5;
        dot.layer.borderColor = [UIColor whiteColor].CGColor;
        dot.backgroundColor = [UIColor clearColor];
        [dot addConstraint:[NSLayoutConstraint constraintWithItem:dot attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:16]];
        [dot addConstraint:[NSLayoutConstraint constraintWithItem:dot attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:16]];
        [self.dotStackView addArrangedSubview:dot];
        [self.dotViews addObject:dot];
    }

    // 数字パッド
    self.numpadView = [UIView new];
    self.numpadView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.numpadView];

    NSArray *buttonLabels = @[@"1", @"2", @"3", @"4", @"5", @"6", @"7", @"8", @"9", @"", @"0", @"⌫"];
    for (NSInteger i = 0; i < buttonLabels.count; i++) {
        NSString *label = buttonLabels[i];
        if ([label isEqualToString:@""]) continue;

        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.translatesAutoresizingMaskIntoConstraints = NO;
        btn.layer.cornerRadius = 35;
        btn.layer.borderWidth = 0.5;
        btn.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.3].CGColor;
        btn.backgroundColor = [UIColor colorWithWhite:0.25 alpha:1.0];
        btn.titleLabel.font = [UIFont systemFontOfSize:24 weight:UIFontWeightLight];
        [btn setTitle:label forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor colorWithWhite:0.6 alpha:1.0] forState:UIControlStateHighlighted];
        btn.tag = i;
        [btn addTarget:self action:@selector(buttonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.numpadView addSubview:btn];
    }

    // レイアウト
    [NSLayoutConstraint activateConstraints:@[
        [self.titleLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.titleLabel.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:60],

        [self.messageLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.messageLabel.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:12],

        [self.dotStackView.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.dotStackView.topAnchor constraintEqualToAnchor:self.messageLabel.bottomAnchor constant:32],

        [self.numpadView.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.numpadView.topAnchor constraintEqualToAnchor:self.dotStackView.bottomAnchor constant:48],
        [self.numpadView.widthAnchor constraintEqualToConstant:260],
        [self.numpadView.heightAnchor constraintEqualToConstant:350],
    ]];

    // 数字パッドのボタン配置
    CGFloat btnSize = 70;
    CGFloat hSpacing = (260 - btnSize * 3) / 2;
    CGFloat vSpacing = (350 - btnSize * 4) / 3;
    NSArray *positions = @[@0, @1, @2, @3, @4, @5, @6, @7, @8, @9, @10, @11];
    NSArray *buttonLabels2 = @[@"1", @"2", @"3", @"4", @"5", @"6", @"7", @"8", @"9", @"", @"0", @"⌫"];
    NSInteger btnIdx = 0;
    for (NSInteger i = 0; i < buttonLabels2.count; i++) {
        if ([buttonLabels2[i] isEqualToString:@""]) continue;
        UIButton *btn = (UIButton *)[self.numpadView viewWithTag:i];
        if (!btn) continue;
        NSInteger row = i / 3;
        NSInteger col = i % 3;
        btn.frame = CGRectMake(col * (btnSize + hSpacing), row * (btnSize + vSpacing), btnSize, btnSize);
        btnIdx++;
    }
}

- (void)buttonTapped:(UIButton *)sender {
    NSString *title = [sender titleForState:UIControlStateNormal];
    if ([title isEqualToString:@"⌫"]) {
        if (self.enteredCode.length > 0) {
            self.enteredCode = [self.enteredCode substringToIndex:self.enteredCode.length - 1];
            [self updateDots];
        }
    } else {
        if (self.enteredCode.length < kPasscodeLength) {
            self.enteredCode = [self.enteredCode stringByAppendingString:title];
            [self updateDots];
            if (self.enteredCode.length == kPasscodeLength) {
                [self handleFullEntry];
            }
        }
    }
}

- (void)updateDots {
    for (NSInteger i = 0; i < kPasscodeLength; i++) {
        UIView *dot = self.dotViews[i];
        BOOL filled = i < (NSInteger)self.enteredCode.length;
        dot.backgroundColor = filled ? [UIColor whiteColor] : [UIColor clearColor];
    }
}

- (void)handleFullEntry {
    if (self.action == JPPasscodeActionEnter) {
        if ([self.enteredCode isEqualToString:self.passcode]) {
            if ([self.delegate respondsToSelector:@selector(JPPasscodeViewControllerDidEnterPasscode:)]) {
                [self.delegate JPPasscodeViewControllerDidEnterPasscode:self];
            }
        } else {
            [self showError:@"パスコードが違います"];
        }
    } else {
        // Set モード
        if (self.firstEnteredCode == nil) {
            // 1回目入力完了 → 確認入力へ
            self.firstEnteredCode = self.enteredCode;
            self.enteredCode = @"";
            self.titleLabel.text = @"もう一度入力してください";
            [self updateDots];
        } else {
            // 2回目入力完了 → 一致確認
            if ([self.enteredCode isEqualToString:self.firstEnteredCode]) {
                self.passcode = self.enteredCode;
                if ([self.delegate respondsToSelector:@selector(JPPasscodeViewControllerDidSetPasscode:)]) {
                    [self.delegate JPPasscodeViewControllerDidSetPasscode:self];
                }
            } else {
                self.firstEnteredCode = nil;
                self.titleLabel.text = @"パスコードを設定";
                [self showError:@"一致しません。最初からやり直してください"];
            }
        }
    }
}

- (void)showError:(NSString *)message {
    self.enteredCode = @"";
    [self updateDots];
    self.messageLabel.text = message;

    // シェイクアニメーション
    CAKeyframeAnimation *shake = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    shake.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];
    shake.duration = 0.4;
    shake.values = @[@(-10), @(10), @(-8), @(8), @(-4), @(4), @0];
    [self.dotStackView.layer addAnimation:shake forKey:@"shake"];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.messageLabel.text = @"";
    });
}

@end
