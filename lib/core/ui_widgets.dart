import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'app_constants.dart';
import 'app_theme.dart';

// زن متقدم مع تأثيرات
class AdvancedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final double? borderRadius;
  final FontWeight? fontWeight;
  final double? fontSize;

  const AdvancedButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.borderRadius,
    this.fontWeight,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius ?? AppConstants.spacingSmall),
        gradient: LinearGradient(
          colors: [
            backgroundColor ?? AppConstants.primaryColor,
            (backgroundColor ?? AppConstants.primaryColor).withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? AppConstants.spacingSmall),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: textColor ?? Colors.white,
            fontWeight: fontWeight ?? FontWeight.bold,
            fontSize: fontSize ?? AppConstants.textSizeMedium,
          ),
        ),
      ),
    );
  }
}

// بطاقة متقدمة مع تأثيرات
class AdvancedCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final Color? color;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool? enableFeedback;

  const AdvancedCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.color,
    this.borderRadius,
    this.padding,
    this.margin,
    this.onTap,
    this.enableFeedback,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin ?? const EdgeInsets.all(AppConstants.spacingSmall),
      child: Material(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(borderRadius ?? AppConstants.spacingMedium),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius ?? AppConstants.spacingMedium),
          splashColor: AppConstants.primaryColor.withOpacity(0.2),
          highlightColor: AppConstants.primaryColor.withOpacity(0.1),
          enableFeedback: enableFeedback ?? true,
          child: padding != null 
            ? Padding(padding: padding!, child: child)
            : child,
        ),
      ),
    );
  }
}

// شريط تقدم متقدم
class AdvancedProgressBar extends StatelessWidget {
  final double percent;
  final String? label;
  final Color? color;
  final Color? backgroundColor;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;

  const AdvancedProgressBar({
    super.key,
    required this.percent,
    this.label,
    this.color,
    this.backgroundColor,
    this.height,
    this.width,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height ?? AppConstants.spacingMedium,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.grey.withOpacity(0.2),
        borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.spacingSmall),
      ),
      child: Stack(
        children: [
          FractionallyBoxed(
            alignment: Alignment.centerLeft,
            widthFactor: percent.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: color ?? AppConstants.primaryColor,
                borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.spacingSmall),
              ),
            ),
          ),
          if (label != null)
            Center(
              child: Text(
                label!,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// مؤشر شبح للتحميل
class LoadingShimmer extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const LoadingShimmer({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.spacingSmall),
        ),
      ),
    );
  }
}

// قائمة مخصصة
class AdvancedListTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool? selected;
  final EdgeInsetsGeometry? contentPadding;

  const AdvancedListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: AppConstants.spacingSmall / 2,
      ),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        leading: leading,
        trailing: trailing,
        onTap: onTap,
        selected: selected ?? false,
        selectedTileColor: AppConstants.primaryColor.withOpacity(0.1),
        contentPadding: contentPadding ?? const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMedium,
          vertical: AppConstants.spacingSmall,
        ),
      ),
    );
  }
}

// حقل نص مخصص
class CustomTextField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final String? initialValue;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final bool? obscureText;
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final bool? enabled;
  final Widget? suffixIcon;
  final EdgeInsetsGeometry? contentPadding;

  const CustomTextField({
    super.key,
    this.labelText,
    this.hintText,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.obscureText,
    this.maxLines,
    this.keyboardType,
    this.controller,
    this.validator,
    this.enabled,
    this.suffixIcon,
    this.contentPadding,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      obscureText: widget.obscureText ?? false,
      maxLines: widget.maxLines ?? 1,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      enabled: widget.enabled ?? true,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        suffixIcon: widget.suffixIcon,
        contentPadding: widget.contentPadding ?? const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMedium,
          vertical: AppConstants.spacingMedium,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.spacingSmall),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.spacingSmall),
          borderSide: const BorderSide(
            color: AppConstants.primaryColor,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.spacingSmall),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.spacingSmall),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
    );
  }
}

// حقل اختيار مخصص
class CustomDropdown<T> extends StatefulWidget {
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? hintText;
  final String? labelText;
  final EdgeInsetsGeometry? contentPadding;

  const CustomDropdown({
    super.key,
    required this.items,
    this.onChanged,
    this.value,
    this.hintText,
    this.labelText,
    this.contentPadding,
  });

  @override
  State<CustomDropdown> createState() => _CustomDropdownState();
}

class _CustomDropdownState<T> extends State<CustomDropdown<T>> {
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      items: widget.items,
      onChanged: widget.onChanged,
      value: widget.value,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        contentPadding: widget.contentPadding ?? const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMedium,
          vertical: AppConstants.spacingMedium,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.spacingSmall),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.spacingSmall),
          borderSide: const BorderSide(
            color: AppConstants.primaryColor,
            width: 2,
          ),
        ),
      ),
      icon: const Icon(Icons.arrow_drop_down),
      iconSize: 24,
      elevation: 16,
      style: const TextStyle(color: AppConstants.textColor),
    );
  }
}

// حقل تبويب مخصص
class CustomTabBar extends StatelessWidget {
  final List<String> tabs;
  final int currentIndex;
  final Function(int) onTap;
  final Color? indicatorColor;
  final Color? labelColor;
  final Color? unselectedLabelColor;

  const CustomTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
    this.indicatorColor,
    this.labelColor,
    this.unselectedLabelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.spacingSmall),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DefaultTabController(
        length: tabs.length,
        initialIndex: currentIndex,
        child: TabBar(
          tabs: tabs.map((tab) => Tab(text: tab)).toList(),
          indicatorColor: indicatorColor ?? AppConstants.primaryColor,
          labelColor: labelColor ?? AppConstants.primaryColor,
          unselectedLabelColor: unselectedLabelColor ?? Colors.grey,
          indicatorWeight: 3,
          isScrollable: true,
          onTap: onTap,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        ),
      ),
    );
  }
}

// دالة مساعدة لإنشاء FractionallyBoxed
class FractionallyBoxed extends StatelessWidget {
  final Widget child;
  final AlignmentGeometry alignment;
  final double widthFactor;
  final double heightFactor;

  const FractionallyBoxed({
    super.key,
    required this.child,
    required this.alignment,
    required this.widthFactor,
    this.heightFactor = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: alignment,
      widthFactor: widthFactor.clamp(0.0, 1.0),
      heightFactor: heightFactor.clamp(0.0, 1.0),
      child: child,
    );
  }
}
