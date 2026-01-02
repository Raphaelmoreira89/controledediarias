import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dashboard_page.dart';

enum Perfil { comum, lider, admin }

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate Profundo
      body: Stack(
        children: [
          // Efeito de fundo sutil
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [const Color(0xFF3B82F6).withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: const Icon(Icons.account_balance_rounded, size: 72, color: Color(0xFF3B82F6)),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'SMF',
                          style: GoogleFonts.montserrat(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'PAGAMENTOS & AUDITORIA',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF94A3B8),
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 60),
                        _buildModernButton(context, 'ADMINISTRADOR', Icons.analytics_outlined, const Color(0xFF3B82F6), Perfil.admin),
                        const SizedBox(height: 16),
                        _buildModernButton(context, 'LANÇADOR LÍDER', Icons.verified_user_outlined, const Color(0xFFF59E0B), Perfil.lider),
                        const SizedBox(height: 16),
                        _buildModernButton(context, 'LANÇADOR COMUM', Icons.edit_calendar_outlined, const Color(0xFF10B981), Perfil.comum),
                      ],
                    ),
                  ),
                ),
              ),
              // Copyright fixo no rodapé
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Text(
                  'Copyright © CMdesenvolvimento',
                  style: GoogleFonts.inter(
                    color: Colors.white24,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernButton(BuildContext context, String title, IconData icon, Color color, Perfil perfil) {
    return Container(
      width: double.infinity,
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (context) => DashboardPage(perfil: perfil))
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 20),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded, color: Colors.white24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
