import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/cart_view_model.dart';
import '../theme.dart';

class OfferSlideData {
  final String imageUrl;
  final String title;
  final String subtitle;
  final String voucherCode;
  final Color themeColor;

  const OfferSlideData({
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.voucherCode,
    required this.themeColor,
  });
}

class AutoAnimatedOfferCarousel extends StatefulWidget {
  const AutoAnimatedOfferCarousel({super.key});

  @override
  State<AutoAnimatedOfferCarousel> createState() => _AutoAnimatedOfferCarouselState();
}

class _AutoAnimatedOfferCarouselState extends State<AutoAnimatedOfferCarousel> {
  late PageController _pageController;
  Timer? _carouselTimer;
  int _currentPage = 0;

  final List<OfferSlideData> _offers = const [
    OfferSlideData(
      imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=600',
      title: '50% OFF HAVELI DESI & BURGERS',
      subtitle: 'Tap to apply code: PANDA50',
      voucherCode: 'PANDA50',
      themeColor: AppColors.primaryPink,
    ),
    OfferSlideData(
      imageUrl: 'https://images.unsplash.com/photo-1526367790999-0150786686a2?w=600',
      title: 'FREE DELIVERY ON ALL ORDERS',
      subtitle: 'Min spend \$8 • Code: FREEDEL',
      voucherCode: 'FREEDEL',
      themeColor: AppColors.accentTeal,
    ),
    OfferSlideData(
      imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=600',
      title: 'PANDAMART 15-MIN GROCERIES',
      subtitle: 'Fresh produce & snacks to your door',
      voucherCode: 'PANDA50',
      themeColor: Color(0xFFD97706),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9, initialPage: 0);
    _startAutoSlideTimer();
  }

  void _startAutoSlideTimer() {
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_pageController.hasClients) {
        _currentPage = (_currentPage + 1) % _offers.length;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _applyVoucher(BuildContext context, String code) {
    final cartVM = context.read<CartViewModel>();
    cartVM.applyVoucherCode(code);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎉 Promo Code "$code" Applied Successfully to Cart!'),
        backgroundColor: AppColors.primaryPink,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Larger Auto Animated PageView Offer Container (215px - zero overflow)
        SizedBox(
          height: 215,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _offers.length,
            itemBuilder: (context, index) {
              final offer = _offers[index];
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double value = 1.0;
                  if (_pageController.position.haveDimensions) {
                    value = (_pageController.page! - index);
                    value = (1 - (value.abs() * 0.10)).clamp(0.90, 1.0);
                  }
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                child: InkWell(
                  onTap: () => _applyVoucher(context, offer.voucherCode),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: offer.themeColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: offer.themeColor.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Background image with gradient blend overlay
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.network(
                              offer.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(color: offer.themeColor),
                            ),
                          ),
                        ),

                        // Gradient protection overlay
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                colors: [
                                  offer.themeColor.withValues(alpha: 0.95),
                                  offer.themeColor.withValues(alpha: 0.35),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                        ),

                        // Offer Text & Button Details
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.local_fire_department, size: 14, color: AppColors.primaryPink),
                                    const SizedBox(width: 4),
                                    Text(
                                      'EXCLUSIVE SUMMER OFFER',
                                      style: TextStyle(
                                        color: offer.themeColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                offer.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  height: 1.2,
                                  shadows: [Shadow(color: Colors.black45, blurRadius: 6)],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                offer.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Tap to Claim Code',
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(Icons.arrow_forward, color: Colors.white, size: 13),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // Animated Page Indicator Pills
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_offers.length, (index) {
            final isActive = _currentPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: isActive ? 22 : 6,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primaryPink : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}
