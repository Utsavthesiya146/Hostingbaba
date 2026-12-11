import 'package:flutter/material.dart';

class ServiceItem {
  const ServiceItem({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String path;
  final IconData icon;
}

class AppConfig {
  AppConfig._();

  static const String appName = 'Hosting Baba';
  static const String baseUrl = 'https://webhostingbaba.com/';
  static const String primaryHost = 'webhostingbaba.com';

  // Brand palette synced with webhostingbaba.com CSS tokens
  static const Color primaryRed = Color(0xFFFF1C21);
  static const Color backgroundDark = Color(0xFF0B0B0F);
  static const Color cardDark = Color(0xFF1A1A22);
  static const Color borderDark = Color(0xFF2A2A36);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFBCBEC9);

  // Contact quick actions synced with website
  static const String supportPhoneUrl = 'tel:+919341873532';
  static const String supportEmailUrl = 'mailto:harri@webhostingbaba.com';
  static const String supportWhatsAppUrl = 'https://wa.me/919341873532';

  static const List<String> allowedInAppHosts = <String>[
    'webhostingbaba.com',
    'www.webhostingbaba.com',
  ];

  static const List<String> externalSocialHosts = <String>[
    'wa.me',
    'api.whatsapp.com',
    'whatsapp.com',
    'instagram.com',
    'www.instagram.com',
    'facebook.com',
    'www.facebook.com',
    'm.facebook.com',
    'youtube.com',
    'www.youtube.com',
    'youtu.be',
    'linkedin.com',
    'www.linkedin.com',
    'play.google.com',
    'apps.apple.com',
  ];

  static const List<ServiceItem> services = <ServiceItem>[
    ServiceItem(
      title: 'Web Design Services',
      subtitle: 'Custom UI/UX & responsive website design',
      path: 'web_design_services',
      icon: Icons.design_services_rounded,
    ),
    ServiceItem(
      title: 'Web Development Services',
      subtitle: 'Full-stack, e-commerce & scalable web apps',
      path: 'web_development_services',
      icon: Icons.code_rounded,
    ),
    ServiceItem(
      title: 'Mobile App Development',
      subtitle: 'Android & iOS native and cross-platform apps',
      path: 'mobile_app_development',
      icon: Icons.phone_android_rounded,
    ),
    ServiceItem(
      title: 'Digital Marketing',
      subtitle: 'Performance campaigns & brand growth',
      path: 'digital_marketing',
      icon: Icons.campaign_rounded,
    ),
    ServiceItem(
      title: 'SEO Services',
      subtitle: 'Search engine optimization & organic ranking',
      path: 'seo',
      icon: Icons.trending_up_rounded,
    ),
    ServiceItem(
      title: 'Search Engine Marketing',
      subtitle: 'Targeted Google Ads & PPC management',
      path: 'search_engine_marketing',
      icon: Icons.ads_click_rounded,
    ),
    ServiceItem(
      title: 'Social Media Marketing',
      subtitle: 'Content, reels & paid social growth',
      path: 'social_media_marketing',
      icon: Icons.share_rounded,
    ),
    ServiceItem(
      title: 'Graphic Design',
      subtitle: 'Logos, branding & visual creative assets',
      path: 'graphic_design',
      icon: Icons.palette_rounded,
    ),
    ServiceItem(
      title: 'WhatsApp Bulk Messaging',
      subtitle: 'Automated customer outreach & campaigns',
      path: 'whatsapp_bulk_messaging',
      icon: Icons.chat_rounded,
    ),
    ServiceItem(
      title: 'Marketing Services',
      subtitle: '360-degree online & offline marketing',
      path: 'marketing_services',
      icon: Icons.rocket_launch_rounded,
    ),
    ServiceItem(
      title: 'Print Media Advertising',
      subtitle: 'Brochures, newspapers & print campaigns',
      path: 'print_media_advertising',
      icon: Icons.newspaper_rounded,
    ),
    ServiceItem(
      title: 'Electronic Media Advertising',
      subtitle: 'TV, radio & digital broadcast promotions',
      path: 'electronic_media_advertising',
      icon: Icons.tv_rounded,
    ),
    ServiceItem(
      title: 'Outdoor Advertising',
      subtitle: 'Hoardings, billboards & transit ads',
      path: 'outdoor_advertising',
      icon: Icons.signpost_rounded,
    ),
  ];

  static String resolveUrl(String path) {
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl$clean';
  }
}

