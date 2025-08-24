# Changelog

All notable changes to PowerShell Font Renamer will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-08-24

### Added
- Initial release of PowerShell Font Renamer
- Smart font analysis with automatic extraction of Family, Subfamily, and Version information
- Standardized naming convention: `Family (Subfamily) (vVersion).ext`
- Support for multiple font formats: TTF, OTF, WOFF, WOFF2
- Automatic font organization with processed fonts moved to `Processed_Fonts` directory
- Comprehensive logging system with timestamped log files
- Simulation mode (`-WhatIf`) for testing changes before applying
- Intelligent subfamily detection for various font weights and styles:
  - Weight recognition: Thin, Light, Regular, Medium, SemiBold, Bold, ExtraBold, Black
  - Style recognition: Italic, Normal
  - Combination support: Bold Italic, Light Italic, etc.
- Advanced version detection from multiple sources:
  - Font metadata extraction
  - Filename pattern recognition (`v2.1`, `Version1.5`)
  - Fallback to default version (`v1.0`)
- Error handling for corrupt or problematic fonts
- File conflict prevention with existing file checks
- Clean console output with color-coded status messages
- Built-in help system with `Show-Help` command
- Support for custom directory processing with `-Path` parameter
- Detailed operation statistics in summary reports

### Features
- **Font Processing**: Automatically rename fonts with standardized naming
- **Organization**: Separate processed fonts from problematic ones
- **Logging**: Complete operation history with detailed information
- **Safety**: Simulation mode and comprehensive error handling
- **Flexibility**: Custom path support and multiple format compatibility
- **User-Friendly**: Color-coded output and helpful error messages

### Technical Details
- Utilizes .NET `System.Drawing` assembly for font analysis
- Implements robust regex patterns for subfamily and version detection
- Case-insensitive filename analysis
- UTF-8 encoded log files with proper formatting
- Thread-safe file operations with proper error handling

---

## Future Releases

### Planned Features for v1.1.0
- [ ] GUI interface for non-technical users
- [ ] Batch processing improvements
- [ ] Additional font format support
- [ ] Custom naming templates
- [ ] Font validation and health checks

### Under Consideration
- [ ] Integration with font management systems
- [ ] Cloud storage support
- [ ] Multi-language font name handling
- [ ] Font duplicate detection
- [ ] Metadata preservation options

---

## Release Notes

### v1.0.0 Release Notes
This initial release provides a complete solution for font file management with professional-grade features:

- **Reliability**: Extensively tested with various font files and edge cases
- **Performance**: Efficient processing of large font collections
- **Maintainability**: Clean, well-documented PowerShell code
- **Extensibility**: Modular design for future enhancements

The script has been designed with font professionals and designers in mind, providing enterprise-level reliability while remaining accessible to everyday users.

---

## Version History

| Version | Date | Description |
|---------|------|-------------|
| 1.0.0 | 2025-08-24 | Initial public release |

---

## Breaking Changes

### From Pre-Release to v1.0.0
- Finalized API for public release
- Standardized naming convention format
- Established consistent logging format

---

## Migration Guide

### First-Time Users
No migration required. Follow the installation instructions in README.md.

---

## Support and Feedback

For bug reports, feature requests, or general feedback:
- Open an issue on GitHub
- Check existing issues before creating new ones
- Provide detailed information for bug reports including log files

---

*This changelog is maintained manually and updated with each release.*