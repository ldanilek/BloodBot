//
//  BBChooserViewController.m
//  BloodBot
//
//  Created by Lee Danilek on 5/31/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "BBChooserViewController.h"

#import "BBObject.h"

@interface BBChooserViewController () <UIScrollViewDelegate>

@property CGSize layoutSize;
@property (nonatomic) NSArray<UIView *> *choiceViews;
@property (weak) UIPageControl *pager;

@end

@implementation BBChooserViewController

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    CGFloat width = scrollView.bounds.size.width;
    if (width > 0) [self selectChoice:(int)lround(scrollView.contentOffset.x / width)];
}

- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    if (!decelerate) [self scrollViewDidEndDecelerating:scrollView];
}

- (void)selectChoice:(int)choice {
    if (choice < 0 || choice >= [self choiceCount]) return;
    self.currentChoice=choice;
    self.pager.currentPage=choice;
    NSString *description;
    NSString *name = [self nameForChoice:choice description:&description];
    [self.delegate chooser:self chose:choice named:name];
}

- (NSString *)nameForChoice:(int)choice description:(NSString **)description {
    NSString *name;
    switch (self.chooserType) {
        case BBPersonChooser:
        {
            name = PEOPLE_NAMES[choice];
            switch ((BBPerson)choice) {
                case BBPersonAverage:
                    *description=@"Sue is a female human with average blood.";
                    break;
                    
                case BBPersonSickle:
                    *description=@"Larry is young male with Sickle-cell anemia. His shrivelled red blood cells carry less oxygen, but make him resistant to HIV and Malaria.";
                    break;
                    
                default:
                    break;
            }
        }
            break;
            
        case BBPathogenChooser:
        {
            name=PATHOGEN_NAMES[choice];
            switch ((BBPathogenType)choice) {
                case BBPathogenTB:
                    //http://www.buzzle.com/articles/bacterial-blood-infection.html
                    //from wikipedia and cdc.gov/tb
                    *description=@"TB spreads through the air and has a tendency to become resistant to treatment. This bacteria usually infects the lungs but can also attack the brain or other organs.";
                    break;
                    
                case BBPathogenHIV:
                    *description = @"Human Immunodeficiency Virus (HIV) causes Acquired ImmunoDeficiency Syndrome (AIDS). The virus corrupts white blood cells to reproduce.";
                    break;
                    
                case BBPathogenMalaria:
                    *description = @"Spread by mosquitos, the protozoans which cause Malaria reproduce in the red blood cells.";
                    break;
                    
                default:
                    break;
            }
        }
            break;
            
        case BBLocationChooser:
        {
            name=LOCATION_NAMES[choice];
            switch ((BBLocation)choice) {
                    
                case BBLocationPulmonaryArtery:
                    *description = @"Deoxygenated blood straight from the heart's right ventricle travels through the pulmonary artery to the lungs.";
                    break;
                    
                case BBLocationPulmonaryVein:
                    *description = @"Freshly oxygenated blood moves from the lungs, through the pulmonary vein, to the left atrium of the heart.";
                    break;
                    
                case BBLocationCarotidArtery:
                    *description = @"The carotid arteries carry oxygenated blood to the brain.";
                    break;
                    
                case BBLocationVenaCava:
                    *description = @"After blood has circulated around the body, it returns to the heart through the vena cava. This blood is slow, under low pressure, and deoxygenated.";
                    break;
                    
                default:
                    break;
            }
        }
            break;
            
        default:
            break;
    }
    return name;
}

- (UIView *)viewForChoice:(int)choice {
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(choice*self.view.bounds.size.width, 0, self.view.bounds.size.width, self.view.bounds.size.height)];
    NSString *description;
    NSString *name = [self nameForChoice:choice description:&description];
    CGSize LABEL_SIZE = CGSizeMake(self.view.bounds.size.width, 50);
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(view.bounds.size.width/2-LABEL_SIZE.width/2, 30, LABEL_SIZE.width, LABEL_SIZE.height)];
    label.textAlignment=NSTextAlignmentCenter;
    label.adjustsFontSizeToFitWidth=YES;
    label.font=[UIFont fontWithName:BBFONT size:35];
    label.text=name;
    [view addSubview:label];
    CGSize DESCRIPTION_SIZE = CGSizeMake(MAX(0, view.bounds.size.width-40), MAX(0, view.bounds.size.height-146));
    UITextView *textView = [[UITextView alloc] initWithFrame:CGRectMake(view.bounds.size.width/2-DESCRIPTION_SIZE.width/2, 100, DESCRIPTION_SIZE.width, DESCRIPTION_SIZE.height)];
    textView.editable=NO;
    textView.font=[UIFont fontWithName:BBFONT size:20];
    textView.text=description;
    [view addSubview:textView];
    return view;
}

- (int)choiceCount {
    switch (self.chooserType) {
        case BBLocationChooser:
            return (int)LOCATION_NAMES.count;
            break;
            
            case BBPathogenChooser:
            return (int)PATHOGEN_NAMES.count;
            break;
            
            case BBPersonChooser:
            return (int)PEOPLE_NAMES.count;
            break;
            
        default:
            return 0;
            break;
    }
    return 0;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.scrollView.accessibilityIdentifier=@"levelChooser";
    self.scrollView.showsHorizontalScrollIndicator=NO;
    self.scrollView.contentInsetAdjustmentBehavior=UIScrollViewContentInsetAdjustmentNever;
    self.scrollView.pagingEnabled=YES;
    self.scrollView.delegate=self;
    UIPageControl *pages = [[UIPageControl alloc] initWithFrame:CGRectZero];
    pages.numberOfPages=[self choiceCount];
    pages.currentPage=self.currentChoice;
    pages.pageIndicatorTintColor = [UIColor colorWithWhite:0 alpha:0.2];
    pages.currentPageIndicatorTintColor = [UIColor colorWithWhite:0.6 alpha:1];
    [pages addTarget:self action:@selector(pagerChanged:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:pages];
    self.pager=pages;
}

- (void)pagerChanged:(UIPageControl *)pager {
    [self selectChoice:(int)pager.currentPage];
    [self.scrollView setContentOffset:CGPointMake(self.currentChoice * self.layoutSize.width, 0) animated:YES];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize size = self.view.bounds.size;
    if (size.width > 0 && size.height > 0 && !CGSizeEqualToSize(size, self.layoutSize)) {
        self.layoutSize=size;
        for (UIView *page in self.choiceViews) [page removeFromSuperview];
        NSMutableArray<UIView *> *choices = [NSMutableArray array];
        for (int i=0; i<[self choiceCount]; i++) {
            UIView *page = [self viewForChoice:i];
            [choices addObject:page];
            [self.scrollView addSubview:page];
        }
        self.choiceViews=choices;
        self.pager.frame=CGRectMake(0, size.height-44, size.width, 44);
        self.scrollView.contentSize = CGSizeMake(size.width*[self choiceCount], size.height);
        [self.scrollView setContentOffset:CGPointMake(self.currentChoice * size.width, 0) animated:NO];
    }
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
