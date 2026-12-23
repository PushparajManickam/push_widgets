// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:push_widgets/push_widgets.dart';

/// A gallery of every push_widgets category.
void main() => runApp(const PushWidgetsExampleApp());

const _inr = PWMoneyFormat(symbol: '₹', indianGrouping: true);

class PushWidgetsExampleApp extends StatefulWidget {
  const PushWidgetsExampleApp({super.key});

  @override
  State<PushWidgetsExampleApp> createState() => _PushWidgetsExampleAppState();
}

class _PushWidgetsExampleAppState extends State<PushWidgetsExampleApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'push_widgets gallery',
    debugShowCheckedModeBanner: false,
    theme: PWTheme.build(tokens: PWTokens.light.copyWith(moneyFormat: _inr)),
    darkTheme: PWTheme.build(
      brightness: Brightness.dark,
      tokens: PWTokens.dark.copyWith(moneyFormat: _inr),
    ),
    themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
    home: GalleryHome(
      isDark: _isDark,
      onToggleTheme: () => setState(() => _isDark = !_isDark),
    ),
  );
}

class GalleryHome extends StatefulWidget {
  const GalleryHome({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<GalleryHome> createState() => _GalleryHomeState();
}

class _GalleryHomeState extends State<GalleryHome> {
  int _tab = 0;

  static const _pages = <Widget>[
    _ButtonsPage(),
    _FormsPage(),
    _FeedbackPage(),
    _ContentPage(),
    _PaymentsPage(),
  ];

  @override
  Widget build(BuildContext context) => PWKeyboardDismisser(
    child: PWAdaptiveScaffold(
      appBar: PWAppBar(
        title: 'push_widgets',
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Light theme' : 'Dark theme',
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [
        PWDestination(icon: Icon(Icons.smart_button), label: 'Buttons'),
        PWDestination(icon: Icon(Icons.edit_note), label: 'Forms'),
        PWDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Feedback'),
        PWDestination(icon: Icon(Icons.dashboard_outlined), label: 'Content'),
        PWDestination(icon: Icon(Icons.payments_outlined), label: 'Payments'),
      ],
      body: _pages[_tab],
    ),
  );
}

/// Scrollable, width-capped page with section headers.
class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: PWMaxWidth(
      padding: const EdgeInsets.all(16),
      child: PWStaggeredList(children: children),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: PWColumn(
      gap: 12,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PWSectionHeader(title: title),
        ...children,
      ],
    ),
  );
}

// ---------------------------------------------------------------- Buttons

class _ButtonsPage extends StatefulWidget {
  const _ButtonsPage();

  @override
  State<_ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends State<_ButtonsPage> {
  int _qty = 1;
  bool _loading = false;

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      _Section('PWButton variants', [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in PWButtonVariant.values)
              PWButton(
                variant: v,
                onPressed: () => showPWSnackBar(context, '${v.name} pressed'),
                child: Text(v.name),
              ),
          ],
        ),
        PWButton(
          variant: PWButtonVariant.filled,
          icon: const Icon(Icons.send),
          isLoading: _loading,
          expanded: true,
          onPressed: () async {
            setState(() => _loading = true);
            await Future<void>.delayed(const Duration(seconds: 2));
            if (mounted) setState(() => _loading = false);
          },
          child: const Text('Send (loading state)'),
        ),
      ]),
      _Section('PWAsyncButton', [
        PWAsyncButton(
          onPressed: () => Future<void>.delayed(const Duration(seconds: 1)),
          child: const Text('Place order'),
        ),
      ]),
      _Section('PWQuantityStepper · PWCopyButton', [
        Row(
          children: [
            PWQuantityStepper(
              value: _qty,
              min: 1,
              max: 10,
              onChanged: (v) => setState(() => _qty = v),
            ),
            const Spacer(),
            const Text('asha@upi'),
            const PWCopyButton(text: 'asha@upi'),
          ],
        ),
      ]),
      _Section('PWSlideToConfirm', [
        PWSlideToConfirm(
          label: 'Slide to pay ₹500',
          onConfirmed: () =>
              showPWSnackBar(context, 'Payment sent', status: PWStatus.success),
        ),
      ]),
      _Section('PWPressable', [
        PWPressable(
          semanticLabel: 'Open offer',
          onTap: () => showPWSnackBar(context, 'Offer opened'),
          child: const PWCard(child: Text('Press me: I scale down on tap')),
        ),
      ]),
    ],
  );
}

// ------------------------------------------------------------------ Forms

class _FormsPage extends StatefulWidget {
  const _FormsPage();

  @override
  State<_FormsPage> createState() => _FormsPageState();
}

class _FormsPageState extends State<_FormsPage> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _dob;
  String _size = 'M';
  double _stars = 4;
  String _query = '';

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      Form(
        key: _formKey,
        child: _Section('Validated form', [
          PWTextField(
            label: 'Full name',
            textInputAction: TextInputAction.next,
            validator: PWValidators.required(),
          ),
          PWTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            validator: PWValidators.compose([
              PWValidators.required(),
              PWValidators.email(),
            ]),
          ),
          PWPasswordField(
            showStrength: true,
            validator: PWValidators.minLength(8),
          ),
          PWAmountField(
            label: 'Amount',
            validator: (paise) =>
                paise == null || paise <= 0 ? 'Enter an amount' : null,
          ),
          PWDateField(
            label: 'Date of birth',
            value: _dob,
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            onChanged: (d) => setState(() => _dob = d),
          ),
          PWButton(
            variant: PWButtonVariant.filled,
            expanded: true,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                showPWSnackBar(context, 'Saved', status: PWStatus.success);
              }
            },
            child: const Text('Submit'),
          ),
        ]),
      ),
      _Section('PWSearchField (debounced)', [
        PWSearchField(onSearch: (q) => setState(() => _query = q)),
        Text(_query.isEmpty ? 'Type to search' : 'Searching for "$_query"'),
      ]),
      _Section('PWOtpField', [
        PWOtpField(
          length: 6,
          onCompleted: (code) => showPWSnackBar(context, 'OTP $code'),
        ),
      ]),
      _Section('PWChipSelector · PWRatingBar', [
        PWChipSelector<String>(
          options: const ['S', 'M', 'L', 'XL'],
          selected: {_size},
          allowEmpty: false,
          onChanged: (s) => setState(() => _size = s.first),
        ),
        PWRatingBar(
          rating: _stars,
          onChanged: (v) => setState(() => _stars = v),
        ),
      ]),
    ],
  );
}

// --------------------------------------------------------------- Feedback

class _FeedbackPage extends StatelessWidget {
  const _FeedbackPage();

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      _Section('Snack bars', [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in PWStatus.values)
              PWButton(
                variant: PWButtonVariant.tonal,
                onPressed: () =>
                    showPWSnackBar(context, '${s.name} message', status: s),
                child: Text(s.name),
              ),
          ],
        ),
      ]),
      _Section('Dialogs and sheets', [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PWButton(
              variant: PWButtonVariant.outlined,
              onPressed: () async {
                final ok = await showPWConfirmDialog(
                  context,
                  title: 'Delete card?',
                  message: 'This cannot be undone.',
                  confirmLabel: 'Delete',
                  destructive: true,
                );
                if (context.mounted) showPWSnackBar(context, 'Confirmed: $ok');
              },
              child: const Text('Confirm'),
            ),
            PWButton(
              variant: PWButtonVariant.outlined,
              onPressed: () async {
                final name = await showPWInputDialog(
                  context,
                  title: 'Rename',
                  validator: PWValidators.required(),
                );
                if (context.mounted && name != null) {
                  showPWSnackBar(context, 'Renamed to $name');
                }
              },
              child: const Text('Input'),
            ),
            PWButton(
              variant: PWButtonVariant.outlined,
              onPressed: () async {
                final src = await showPWActionSheet<String>(
                  context,
                  title: 'Upload photo',
                  actions: const [
                    PWSheetAction(label: 'Camera', value: 'camera'),
                    PWSheetAction(label: 'Gallery', value: 'gallery'),
                  ],
                );
                if (context.mounted && src != null) {
                  showPWSnackBar(context, 'Picked $src');
                }
              },
              child: const Text('Action sheet'),
            ),
            PWButton(
              variant: PWButtonVariant.outlined,
              onPressed: () => showPWBottomSheet(
                context,
                showDragHandle: true,
                child: const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Text('PWBottomSheet'),
                ),
              ),
              child: const Text('Bottom sheet'),
            ),
            PWButton(
              variant: PWButtonVariant.outlined,
              onPressed: () => PWLoadingOverlay.run(
                context,
                () => Future<void>.delayed(const Duration(seconds: 2)),
                message: 'Processing payment…',
              ),
              child: const Text('Loading overlay'),
            ),
          ],
        ),
      ]),
      const _Section('PWInlineMessage', [
        PWInlineMessage(
          status: PWStatus.warning,
          title: 'KYC pending',
          message: 'Complete KYC to raise your limit.',
        ),
      ]),
      const _Section('Skeletons', [
        PWShimmer(
          child: Row(
            children: [
              PWSkeleton.circle(size: 40),
              SizedBox(width: 12),
              Expanded(child: PWSkeleton.text(lines: 2)),
            ],
          ),
        ),
      ]),
      _Section('PWAsyncView', [
        SizedBox(
          height: 160,
          child: PWAsyncView<List<String>>.future(
            future: Future.delayed(
              const Duration(seconds: 2),
              () => ['Groceries', 'Rent'],
            ),
            builder: (context, items) => Text('Loaded: ${items.join(', ')}'),
          ),
        ),
      ]),
      _Section('Empty and error states', [
        const PWEmptyState(
          icon: Icons.shopping_cart_outlined,
          title: 'Your cart is empty',
        ),
        PWErrorState(
          message: 'Check your connection.',
          onRetry: () => showPWSnackBar(context, 'Retrying…'),
        ),
      ]),
    ],
  );
}

// ---------------------------------------------------------------- Content

class _ContentPage extends StatelessWidget {
  const _ContentPage();

  static const _image = 'https://picsum.photos/seed/push_widgets/800/400';

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      _Section('Dashboard', [
        const PWResponsiveGrid(
          minItemWidth: 160,
          children: [
            PWStatCard(
              label: 'Revenue',
              value: '₹4.2L',
              change: 12.5,
              trend: [3, 5, 4, 8, 7, 10],
            ),
            PWStatCard(
              label: 'Orders',
              value: '1,284',
              change: -3.1,
              trend: [9, 7, 8, 6, 7, 5],
            ),
          ],
        ),
        const Row(
          children: [
            PWProgressRing(value: 0.72, center: Text('72%')),
            SizedBox(width: 16),
            Expanded(
              child: PWSegmentedBar(
                segments: [
                  PWSegment(label: 'Food', value: 4200),
                  PWSegment(label: 'Rent', value: 15000),
                  PWSegment(label: 'Travel', value: 2600),
                ],
              ),
            ),
          ],
        ),
      ]),
      const _Section('Cards, avatars and chips', [
        PWCard(
          child: Row(
            children: [
              PWAvatar(name: 'Asha Rao', presence: PWPresence.online),
              SizedBox(width: 12),
              Expanded(child: Text('Asha Rao')),
              PWStatusChip(label: 'Paid', status: PWStatus.success),
            ],
          ),
        ),
        PWCard(
          variant: PWCardVariant.outlined,
          child: PWColumn(
            gap: 4,
            children: [
              PWKeyValueRow(
                label: 'IFSC',
                value: 'HDFC0001234',
                copyable: true,
              ),
              PWKeyValueRow(label: 'Branch', value: 'Chennai'),
            ],
          ),
        ),
      ]),
      _Section('PWExpandableText', [
        PWExpandableText(
          'push_widgets bundles the widgets most apps rebuild from scratch: '
                  'buttons with loading states, validated fields, dialogs, skeletons, '
                  'responsive layouts, motion and pagination. ' *
              3,
          trimLines: 2,
        ),
      ]),
      const _Section('PWTimeline · PWStepIndicator', [
        PWStepIndicator(steps: ['Cart', 'Address', 'Payment'], currentStep: 1),
        PWTimeline(
          steps: [
            PWTimelineStep(
              title: 'Ordered',
              trailing: '10:02',
              state: PWTimelineState.done,
            ),
            PWTimelineStep(title: 'Shipped', state: PWTimelineState.active),
            PWTimelineStep(title: 'Delivered'),
          ],
        ),
      ]),
      _Section('PWNetworkImage · PWBannerCarousel', [
        PWBannerCarousel(
          height: 160,
          borderRadius: BorderRadius.circular(16),
          items: [
            for (var i = 0; i < 3; i++) PWNetworkImage(url: '$_image?i=$i'),
          ],
        ),
      ]),
      _Section('Motion', [
        const PWFadeIn(
          delay: Duration(milliseconds: 200),
          child: Text('PWFadeIn'),
        ),
        const PWSlideIn(child: Text('PWSlideIn')),
        PWSwipeActions(
          endActions: [
            PWSwipeAction(
              label: 'Delete',
              icon: Icons.delete,
              backgroundColor: Colors.red,
              onPressed: () => showPWSnackBar(context, 'Deleted'),
            ),
          ],
          child: const ListTile(title: Text('Swipe me left')),
        ),
        PWButton(
          variant: PWButtonVariant.tonal,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const _InfiniteListPage()),
          ),
          child: const Text('Open PWPaginatedList'),
        ),
      ]),
    ],
  );
}

class _InfiniteListPage extends StatelessWidget {
  const _InfiniteListPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const PWAppBar(title: 'PWPaginatedList'),
    body: PWPaginatedList<int>(
      pageSize: 20,
      fetchPage: (page) async {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        return page < 4 ? List.generate(20, (i) => page * 20 + i + 1) : [];
      },
      itemBuilder: (context, n, i) => ListTile(title: Text('Item $n')),
    ),
  );
}

// --------------------------------------------------------------- Payments

class _PaymentsPage extends StatefulWidget {
  const _PaymentsPage();

  @override
  State<_PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<_PaymentsPage> {
  final _pin = PWPinController();
  bool _wished = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      _Section('PWBalanceCard', [
        PWBalanceCard(
          amount: 1234500,
          actions: [
            PWBalanceAction(icon: Icons.send, label: 'Send', onPressed: () {}),
            PWBalanceAction(
              icon: Icons.qr_code_scanner,
              label: 'Scan',
              onPressed: () {},
            ),
          ],
        ),
      ]),
      const _Section('PWTransactionTile', [
        PWTransactionTile(
          title: 'Swiggy',
          subtitle: 'Today, 1:45 PM',
          amount: 45000,
          type: PWAmountType.debit,
          statusLabel: 'Success',
          status: PWStatus.success,
        ),
        PWTransactionTile(
          title: 'Salary',
          subtitle: 'Yesterday',
          amount: 8500000,
          type: PWAmountType.credit,
        ),
      ]),
      const _Section('PWPaymentCard · PWMaskedText', [
        PWPaymentCard(
          cardNumber: '4111111111111111',
          holderName: 'Asha Rao',
          expiry: '08/28',
        ),
        PWMaskedText(value: '50100123456789', revealable: true, copyable: true),
      ]),
      _Section('Commerce', [
        SizedBox(
          width: 220,
          child: PWProductCard(
            imageUrl: 'https://picsum.photos/seed/shoe/400/400',
            title: 'Running shoes',
            price: 249900,
            compareAtPrice: 349900,
            rating: 4.4,
            isFavorite: _wished,
            onFavoriteToggle: () => setState(() => _wished = !_wished),
            onAddToCart: () => showPWSnackBar(context, 'Added to cart'),
          ),
        ),
        const PWPriceSummary(
          lines: [
            PWSummaryLine(label: 'Subtotal', amount: 199800),
            PWSummaryLine(label: 'Coupon', amount: 20000, isDiscount: true),
            PWSummaryLine(label: 'Delivery', amount: 4900),
          ],
        ),
      ]),
      _Section('PWPinPad', [
        PWPinPad(
          length: 4,
          controller: _pin,
          onCompleted: (code) {
            showPWSnackBar(context, 'PIN entered');
            _pin.clear();
          },
        ),
      ]),
    ],
  );
}
