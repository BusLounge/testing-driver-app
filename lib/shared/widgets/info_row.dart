import 'package:flutter/material.dart';

/// A reusable information row with a label and value
class InfoRow extends StatelessWidget {
  /// The label to display on the left side
  final String label;
  
  /// The value to display on the right side
  final String value;
  
  /// Optional icon to display before the label
  final IconData? icon;
  
  /// Optional color for the icon and label
  final Color? color;
  
  /// Optional text style for the label
  final TextStyle? labelStyle;
  
  /// Optional text style for the value
  final TextStyle? valueStyle;
  
  /// Whether to wrap the row in a card
  final bool isCard;
  
  /// Padding for the row
  final EdgeInsets padding;

  /// Constructor
  const InfoRow({
    Key? key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.labelStyle,
    this.valueStyle,
    this.isCard = false,
    this.padding = const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final rowContent = Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: color, size: 16),
                  SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: labelStyle ??
                        TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color ?? Colors.black87,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: valueStyle ?? TextStyle(color: Colors.black54),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (isCard) {
      return Card(
        margin: EdgeInsets.symmetric(vertical: 4.0),
        child: rowContent,
      );
    }

    return rowContent;
  }
}