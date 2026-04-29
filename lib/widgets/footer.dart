import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color.fromARGB(255, 234, 234, 237),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // -------- BRAND ----------
          Text(
            "RouteHive",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color.fromARGB(255, 89, 85, 160),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Travel smarter. Together.",
            style: GoogleFonts.poppins
          (
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),

          const SizedBox(height: 20),

          // -------- LINKS ----------
          Wrap(
            spacing: 40,
            runSpacing: 16,
            children: [
              _footerSection("Company", [
                "About Us",
                "Careers",
                "Blog",
              ]),
              _footerSection("Support", [
                "Help Centre",
                "Safety",
                "Contact Us",
              ]),
              _footerSection("Legal", [
                "Terms of Service",
                "Privacy Policy",
                "Cookies",
              ]),
            ],
          ),

          const SizedBox(height: 20),

          // -------- SOCIAL ----------
          Row(
            children: const [
              _SocialIcon(
                icon: FontAwesomeIcons.facebookF,
                url: 'https://facebook.com',
              ),
              SizedBox(width: 12),
              _SocialIcon(
                icon: FontAwesomeIcons.xTwitter,
                url: 'https://twitter.com',
              ),
              SizedBox(width: 12),
              _SocialIcon(
                icon: FontAwesomeIcons.instagram,
                url: 'https://instagram.com',
              ),
              SizedBox(width: 12),
              _SocialIcon(
                icon: FontAwesomeIcons.linkedinIn,
                url: 'https://linkedin.com',
              ),
            ],
          ),

          const SizedBox(height: 20),
          Divider(color: Colors.grey.shade300),

          const SizedBox(height: 10),

          // -------- COPYRIGHT ----------
          Text(
            "© 2026 RouteHive. All rights reserved.",
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _footerSection(String title, List<String> items) {
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                item,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------- SOCIAL ICON ----------
class _SocialIcon extends StatefulWidget {
  final IconData icon;
  final String url;

  const _SocialIcon({
    required this.icon,
    required this.url,
  });

  @override
  State<_SocialIcon> createState() => _SocialIconState();
}

class _SocialIconState extends State<_SocialIcon> {
  double scale = 1;

  Future<void> _launch() async {
    await launchUrl(
      Uri.parse(widget.url),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => scale = 1.1),
      onExit: (_) => setState(() => scale = 1),
      child: GestureDetector(
        onTap: _launch,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 150),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                )
              ],
            ),
            child: FaIcon(
              widget.icon,
              size: 14,
              color: const Color.fromARGB(255, 89, 85, 160),
            ),
          ),
        ),
      ),
    );
  }
}