import 'package:flutter/material.dart';

enum BottomNavItem {
  dashboard(Icons.dashboard_outlined, 'Tableau de bord'),
  machines(Icons.build_outlined, 'Machines'),
  maintenance(Icons.construction_outlined, 'Maintenance'),
  reports(Icons.assignment_outlined, 'Rapports'),
  profile(Icons.person_outlined, 'Profil');

  final IconData icon;
  final String label;

  const BottomNavItem(this.icon, this.label);
}

class AppBottomNav extends StatelessWidget {
  final BottomNavItem currentItem;
  final ValueChanged<BottomNavItem> onItemSelected;

  const AppBottomNav({
    super.key,
    required this.currentItem,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: BottomNavItem.values.indexOf(currentItem),
      onTap: (index) => onItemSelected(BottomNavItem.values[index]),
      selectedItemColor: Theme.of(context).primaryColor,
      unselectedItemColor: Colors.grey,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: BottomNavItem.values.map((item) {
        return BottomNavigationBarItem(
          icon: Icon(item.icon),
          label: item.label,
        );
      }).toList(),
    );
  }
}
