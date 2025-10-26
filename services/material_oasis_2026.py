#!/usr/bin/env python3
"""
MATERIAL OASIS 2026 - SYSTÈME DE DESIGN
======================================
Design system unifié pour Oasis 2026 Futuriste Souverain
Thème bleu électrique, composants adaptatifs, responsive design
"""

import json
from typing import Dict, List, Any, Optional, Union
from dataclasses import dataclass, asdict
from enum import Enum
import colorsys
from pathlib import Path

class ColorIntensity(Enum):
    """Intensités de couleurs"""
    ULTRA_LIGHT = "50"
    LIGHT = "100"
    MEDIUM_LIGHT = "200"
    MEDIUM = "300"
    MEDIUM_DARK = "400"
    DARK = "500"
    ULTRA_DARK = "600"
    DEEP = "700"
    DEEPER = "800"
    DEEPEST = "900"

class ComponentSize(Enum):
    """Tailles des composants"""
    XS = "xs"
    SM = "sm"
    MD = "md"
    LG = "lg"
    XL = "xl"

class DeviceBreakpoint(Enum):
    """Points de rupture responsive"""
    MOBILE = "mobile"      # < 768px
    TABLET = "tablet"      # 768px - 1024px
    DESKTOP = "desktop"    # 1024px - 1440px
    LARGE = "large"        # > 1440px

@dataclass
class OasisColor:
    """Couleur Oasis avec variations"""
    name: str
    hex: str
    rgb: tuple
    hsl: tuple
    opacity: float = 1.0
    variations: Dict[str, str] = None
    
    def __post_init__(self):
        if self.variations is None:
            self.variations = {}

@dataclass
class OasisTypography:
    """Typographie Oasis"""
    font_family: str
    font_size: str
    font_weight: str
    line_height: str
    letter_spacing: str
    text_transform: str = "none"

@dataclass
class OasisSpacing:
    """Espacement Oasis"""
    xs: str = "4px"
    sm: str = "8px"
    md: str = "16px"
    lg: str = "24px"
    xl: str = "32px"
    xxl: str = "48px"

@dataclass
class OasisShadow:
    """Ombre Oasis"""
    name: str
    value: str
    description: str

class OasisDesignSystem:
    """Système de design Material Oasis 2026"""
    
    def __init__(self):
        # Configuration principale
        self.name = "Material Oasis 2026"
        self.version = "2.0.0"
        self.theme = "Electric Blue Future"
        
        # Initialiser les composants du design system
        self._init_colors()
        self._init_typography()
        self._init_spacing()
        self._init_shadows()
        self._init_animations()
        self._init_breakpoints()
        self._init_components()
    
    def _init_colors(self):
        """Initialiser la palette de couleurs"""
        
        # Couleur principale : Bleu électrique
        electric_blue = "#0066FF"
        
        # Générer variations automatiquement
        self.colors = {
            "primary": self._generate_color_palette("Primary Electric Blue", electric_blue),
            "secondary": self._generate_color_palette("Secondary Cyan", "#00BFFF"),
            "accent": self._generate_color_palette("Accent Lightning", "#00FFFF"),
            "success": self._generate_color_palette("Success Green", "#00FF88"),
            "warning": self._generate_color_palette("Warning Amber", "#FFC107"),
            "error": self._generate_color_palette("Error Red", "#FF4444"),
            "info": self._generate_color_palette("Info Blue", "#0099FF"),
            "neutral": self._generate_color_palette("Neutral Gray", "#6B7280"),
            "surface": self._generate_color_palette("Surface White", "#FFFFFF"),
            "background": self._generate_color_palette("Background Gray", "#F8FAFC")
        }
        
        # Couleurs sémantiques
        self.semantic_colors = {
            "text": {
                "primary": "#1F2937",
                "secondary": "#6B7280",
                "tertiary": "#9CA3AF",
                "inverse": "#FFFFFF"
            },
            "border": {
                "light": "#E5E7EB",
                "medium": "#D1D5DB",
                "dark": "#9CA3AF"
            },
            "states": {
                "hover": "rgba(0, 102, 255, 0.1)",
                "active": "rgba(0, 102, 255, 0.2)",
                "focus": "rgba(0, 102, 255, 0.3)",
                "disabled": "rgba(107, 114, 128, 0.5)"
            }
        }
    
    def _generate_color_palette(self, name: str, base_hex: str) -> Dict[str, OasisColor]:
        """Générer palette de couleurs avec variations"""
        palette = {}
        
        # Convertir hex en HSL
        rgb = self._hex_to_rgb(base_hex)
        hsl = colorsys.rgb_to_hls(rgb[0]/255, rgb[1]/255, rgb[2]/255)
        
        # Générer variations
        variations = {
            "50": self._lighten_color(base_hex, 0.9),
            "100": self._lighten_color(base_hex, 0.8),
            "200": self._lighten_color(base_hex, 0.6),
            "300": self._lighten_color(base_hex, 0.4),
            "400": self._lighten_color(base_hex, 0.2),
            "500": base_hex,  # Couleur de base
            "600": self._darken_color(base_hex, 0.2),
            "700": self._darken_color(base_hex, 0.4),
            "800": self._darken_color(base_hex, 0.6),
            "900": self._darken_color(base_hex, 0.8)
        }
        
        for intensity, hex_color in variations.items():
            rgb = self._hex_to_rgb(hex_color)
            hsl = colorsys.rgb_to_hls(rgb[0]/255, rgb[1]/255, rgb[2]/255)
            
            palette[intensity] = OasisColor(
                name=f"{name} {intensity}",
                hex=hex_color,
                rgb=rgb,
                hsl=hsl,
                variations=variations
            )
        
        return palette
    
    def _init_typography(self):
        """Initialiser la typographie"""
        self.typography = {
            "heading": {
                "h1": OasisTypography("Inter", "3rem", "700", "1.2", "-0.025em"),
                "h2": OasisTypography("Inter", "2.25rem", "600", "1.3", "-0.02em"),
                "h3": OasisTypography("Inter", "1.875rem", "600", "1.4", "-0.015em"),
                "h4": OasisTypography("Inter", "1.5rem", "500", "1.4", "-0.01em"),
                "h5": OasisTypography("Inter", "1.25rem", "500", "1.5", "-0.005em"),
                "h6": OasisTypography("Inter", "1.125rem", "500", "1.5", "0em")
            },
            "body": {
                "large": OasisTypography("Inter", "1.125rem", "400", "1.7", "0em"),
                "medium": OasisTypography("Inter", "1rem", "400", "1.6", "0em"),
                "small": OasisTypography("Inter", "0.875rem", "400", "1.5", "0.01em"),
                "xs": OasisTypography("Inter", "0.75rem", "400", "1.4", "0.02em")
            },
            "caption": {
                "large": OasisTypography("Inter", "0.875rem", "500", "1.4", "0.015em"),
                "medium": OasisTypography("Inter", "0.75rem", "500", "1.3", "0.02em"),
                "small": OasisTypography("Inter", "0.6875rem", "500", "1.2", "0.025em")
            },
            "code": {
                "inline": OasisTypography("JetBrains Mono", "0.875rem", "400", "1.4", "0em"),
                "block": OasisTypography("JetBrains Mono", "0.8125rem", "400", "1.6", "0em")
            }
        }
    
    def _init_spacing(self):
        """Initialiser l'espacement"""
        self.spacing = OasisSpacing()
        
        # Espacement détaillé
        self.spacing_scale = {
            "0": "0px",
            "1": "2px",
            "2": "4px",
            "3": "8px",
            "4": "12px",
            "5": "16px",
            "6": "20px",
            "7": "24px",
            "8": "32px",
            "9": "40px",
            "10": "48px",
            "12": "64px",
            "16": "96px",
            "20": "128px",
            "24": "192px",
            "32": "256px"
        }
    
    def _init_shadows(self):
        """Initialiser les ombres"""
        self.shadows = {
            "none": OasisShadow("none", "none", "Aucune ombre"),
            "sm": OasisShadow("small", "0 1px 2px 0 rgba(0, 0, 0, 0.05)", "Ombre légère"),
            "md": OasisShadow("medium", "0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06)", "Ombre moyenne"),
            "lg": OasisShadow("large", "0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05)", "Ombre importante"),
            "xl": OasisShadow("extra-large", "0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04)", "Ombre très importante"),
            "2xl": OasisShadow("2x-large", "0 25px 50px -12px rgba(0, 0, 0, 0.25)", "Ombre dramatique"),
            "electric": OasisShadow("electric", "0 0 20px rgba(0, 102, 255, 0.4), 0 0 40px rgba(0, 102, 255, 0.2)", "Ombre électrique"),
            "glow": OasisShadow("glow", "0 0 30px rgba(0, 191, 255, 0.6)", "Lueur bleu cyan")
        }
    
    def _init_animations(self):
        """Initialiser les animations"""
        self.animations = {
            "duration": {
                "fast": "150ms",
                "normal": "250ms",
                "slow": "400ms",
                "slower": "600ms"
            },
            "easing": {
                "linear": "linear",
                "ease": "ease",
                "ease_in": "cubic-bezier(0.4, 0, 1, 1)",
                "ease_out": "cubic-bezier(0, 0, 0.2, 1)",
                "ease_in_out": "cubic-bezier(0.4, 0, 0.2, 1)",
                "electric": "cubic-bezier(0.25, 0.46, 0.45, 0.94)",
                "bounce": "cubic-bezier(0.68, -0.55, 0.265, 1.55)"
            },
            "keyframes": {
                "pulse": {
                    "0%": {"opacity": "1"},
                    "50%": {"opacity": "0.5"},
                    "100%": {"opacity": "1"}
                },
                "electric_pulse": {
                    "0%": {"box-shadow": "0 0 5px rgba(0, 102, 255, 0.5)"},
                    "50%": {"box-shadow": "0 0 20px rgba(0, 102, 255, 0.8)"},
                    "100%": {"box-shadow": "0 0 5px rgba(0, 102, 255, 0.5)"}
                },
                "slide_in": {
                    "0%": {"transform": "translateX(-100%)", "opacity": "0"},
                    "100%": {"transform": "translateX(0)", "opacity": "1"}
                },
                "fade_in": {
                    "0%": {"opacity": "0"},
                    "100%": {"opacity": "1"}
                }
            }
        }
    
    def _init_breakpoints(self):
        """Initialiser les breakpoints responsive"""
        self.breakpoints = {
            "mobile": {"min": "0px", "max": "767px"},
            "tablet": {"min": "768px", "max": "1023px"},
            "desktop": {"min": "1024px", "max": "1439px"},
            "large": {"min": "1440px", "max": "9999px"}
        }
    
    def _init_components(self):
        """Initialiser les composants de base"""
        self.components = {
            "button": self._define_button_component(),
            "input": self._define_input_component(),
            "card": self._define_card_component(),
            "modal": self._define_modal_component(),
            "navigation": self._define_navigation_component(),
            "table": self._define_table_component(),
            "form": self._define_form_component(),
            "layout": self._define_layout_component()
        }
    
    def _define_button_component(self) -> Dict[str, Any]:
        """Définir le composant bouton"""
        return {
            "variants": {
                "primary": {
                    "background": self.colors["primary"]["500"].hex,
                    "color": "#FFFFFF",
                    "border": "none",
                    "hover": {
                        "background": self.colors["primary"]["600"].hex,
                        "transform": "translateY(-1px)",
                        "box_shadow": self.shadows["electric"].value
                    }
                },
                "secondary": {
                    "background": "transparent",
                    "color": self.colors["primary"]["500"].hex,
                    "border": f"1px solid {self.colors['primary']['500'].hex}",
                    "hover": {
                        "background": self.colors["primary"]["50"].hex,
                        "border_color": self.colors["primary"]["600"].hex
                    }
                },
                "success": {
                    "background": self.colors["success"]["500"].hex,
                    "color": "#FFFFFF",
                    "border": "none"
                },
                "danger": {
                    "background": self.colors["error"]["500"].hex,
                    "color": "#FFFFFF",
                    "border": "none"
                }
            },
            "sizes": {
                "xs": {"padding": "6px 12px", "font_size": "0.75rem"},
                "sm": {"padding": "8px 16px", "font_size": "0.875rem"},
                "md": {"padding": "12px 24px", "font_size": "1rem"},
                "lg": {"padding": "16px 32px", "font_size": "1.125rem"},
                "xl": {"padding": "20px 40px", "font_size": "1.25rem"}
            },
            "states": {
                "disabled": {
                    "opacity": "0.5",
                    "cursor": "not-allowed",
                    "pointer_events": "none"
                },
                "loading": {
                    "cursor": "wait",
                    "opacity": "0.8"
                }
            }
        }
    
    def _define_input_component(self) -> Dict[str, Any]:
        """Définir le composant input"""
        return {
            "base": {
                "padding": "12px 16px",
                "border": f"1px solid {self.semantic_colors['border']['medium']}",
                "border_radius": "8px",
                "font_size": "1rem",
                "transition": f"all {self.animations['duration']['normal']} {self.animations['easing']['ease_out']}",
                "background": "#FFFFFF"
            },
            "states": {
                "focus": {
                    "border_color": self.colors["primary"]["500"].hex,
                    "box_shadow": f"0 0 0 3px {self.colors['primary']['100'].hex}",
                    "outline": "none"
                },
                "error": {
                    "border_color": self.colors["error"]["500"].hex,
                    "box_shadow": f"0 0 0 3px {self.colors['error']['100'].hex}"
                },
                "success": {
                    "border_color": self.colors["success"]["500"].hex,
                    "box_shadow": f"0 0 0 3px {self.colors['success']['100'].hex}"
                },
                "disabled": {
                    "background": self.colors["neutral"]["100"].hex,
                    "cursor": "not-allowed",
                    "opacity": "0.6"
                }
            },
            "sizes": {
                "sm": {"padding": "8px 12px", "font_size": "0.875rem"},
                "md": {"padding": "12px 16px", "font_size": "1rem"},
                "lg": {"padding": "16px 20px", "font_size": "1.125rem"}
            }
        }
    
    def _define_card_component(self) -> Dict[str, Any]:
        """Définir le composant carte"""
        return {
            "base": {
                "background": "#FFFFFF",
                "border_radius": "12px",
                "box_shadow": self.shadows["md"].value,
                "padding": "24px",
                "transition": f"all {self.animations['duration']['normal']} {self.animations['easing']['ease_out']}"
            },
            "variants": {
                "elevated": {
                    "box_shadow": self.shadows["lg"].value,
                    "hover": {
                        "box_shadow": self.shadows["xl"].value,
                        "transform": "translateY(-2px)"
                    }
                },
                "electric": {
                    "border": f"1px solid {self.colors['primary']['200'].hex}",
                    "box_shadow": self.shadows["electric"].value
                },
                "flat": {
                    "box_shadow": "none",
                    "border": f"1px solid {self.semantic_colors['border']['light']}"
                }
            },
            "responsive": {
                "mobile": {"padding": "16px"},
                "tablet": {"padding": "20px"},
                "desktop": {"padding": "24px"}
            }
        }
    
    def _define_modal_component(self) -> Dict[str, Any]:
        """Définir le composant modal"""
        return {
            "overlay": {
                "background": "rgba(0, 0, 0, 0.5)",
                "backdrop_filter": "blur(4px)",
                "position": "fixed",
                "top": "0",
                "left": "0",
                "width": "100%",
                "height": "100%",
                "z_index": "1000"
            },
            "container": {
                "background": "#FFFFFF",
                "border_radius": "16px",
                "box_shadow": self.shadows["2xl"].value,
                "max_width": "500px",
                "margin": "auto",
                "position": "relative",
                "top": "50%",
                "transform": "translateY(-50%)"
            },
            "sizes": {
                "sm": {"max_width": "400px"},
                "md": {"max_width": "500px"},
                "lg": {"max_width": "700px"},
                "xl": {"max_width": "900px"},
                "full": {"max_width": "95vw", "max_height": "95vh"}
            },
            "animations": {
                "enter": {
                    "animation": f"fade_in {self.animations['duration']['normal']} {self.animations['easing']['ease_out']}"
                },
                "exit": {
                    "animation": f"fade_out {self.animations['duration']['fast']} {self.animations['easing']['ease_in']}"
                }
            }
        }
    
    def _define_navigation_component(self) -> Dict[str, Any]:
        """Définir le composant navigation"""
        return {
            "header": {
                "background": "#FFFFFF",
                "border_bottom": f"1px solid {self.semantic_colors['border']['light']}",
                "box_shadow": self.shadows["sm"].value,
                "height": "64px",
                "padding": "0 24px"
            },
            "sidebar": {
                "background": self.colors["surface"]["50"].hex,
                "border_right": f"1px solid {self.semantic_colors['border']['light']}",
                "width": "280px",
                "height": "100vh",
                "padding": "24px 0"
            },
            "menu_item": {
                "padding": "12px 24px",
                "transition": f"all {self.animations['duration']['fast']} {self.animations['easing']['ease_out']}",
                "hover": {
                    "background": self.colors["primary"]["50"].hex,
                    "border_right": f"3px solid {self.colors['primary']['500'].hex}"
                },
                "active": {
                    "background": self.colors["primary"]["100"].hex,
                    "color": self.colors["primary"]["700"].hex,
                    "border_right": f"3px solid {self.colors['primary']['500'].hex}"
                }
            }
        }
    
    def _define_table_component(self) -> Dict[str, Any]:
        """Définir le composant tableau"""
        return {
            "container": {
                "background": "#FFFFFF",
                "border_radius": "12px",
                "box_shadow": self.shadows["md"].value,
                "overflow": "hidden"
            },
            "header": {
                "background": self.colors["neutral"]["50"].hex,
                "border_bottom": f"1px solid {self.semantic_colors['border']['medium']}",
                "font_weight": "600"
            },
            "row": {
                "border_bottom": f"1px solid {self.semantic_colors['border']['light']}",
                "hover": {
                    "background": self.colors["primary"]["25"].hex if "25" in self.colors["primary"] else self.colors["primary"]["50"].hex
                }
            },
            "cell": {
                "padding": "16px",
                "vertical_align": "middle"
            }
        }
    
    def _define_form_component(self) -> Dict[str, Any]:
        """Définir le composant formulaire"""
        return {
            "field_group": {
                "margin_bottom": "24px"
            },
            "label": {
                "font_weight": "500",
                "margin_bottom": "8px",
                "color": self.semantic_colors["text"]["primary"]
            },
            "help_text": {
                "font_size": "0.875rem",
                "color": self.semantic_colors["text"]["secondary"],
                "margin_top": "4px"
            },
            "error_message": {
                "font_size": "0.875rem",
                "color": self.colors["error"]["600"].hex,
                "margin_top": "4px"
            }
        }
    
    def _define_layout_component(self) -> Dict[str, Any]:
        """Définir le composant layout"""
        return {
            "container": {
                "max_width": "1200px",
                "margin": "0 auto",
                "padding": "0 24px"
            },
            "grid": {
                "display": "grid",
                "gap": "24px",
                "variants": {
                    "2": {"grid_template_columns": "repeat(2, 1fr)"},
                    "3": {"grid_template_columns": "repeat(3, 1fr)"},
                    "4": {"grid_template_columns": "repeat(4, 1fr)"},
                    "auto": {"grid_template_columns": "repeat(auto-fit, minmax(300px, 1fr))"}
                }
            },
            "flex": {
                "display": "flex",
                "variants": {
                    "row": {"flex_direction": "row"},
                    "column": {"flex_direction": "column"},
                    "center": {"justify_content": "center", "align_items": "center"},
                    "between": {"justify_content": "space-between"},
                    "around": {"justify_content": "space-around"}
                }
            }
        }
    
    def _hex_to_rgb(self, hex_color: str) -> tuple:
        """Convertir hex en RGB"""
        hex_color = hex_color.lstrip('#')
        return tuple(int(hex_color[i:i+2], 16) for i in (0, 2, 4))
    
    def _lighten_color(self, hex_color: str, factor: float) -> str:
        """Éclaircir une couleur"""
        rgb = self._hex_to_rgb(hex_color)
        lightened = tuple(int(c + (255 - c) * factor) for c in rgb)
        return f"#{lightened[0]:02x}{lightened[1]:02x}{lightened[2]:02x}"
    
    def _darken_color(self, hex_color: str, factor: float) -> str:
        """Assombrir une couleur"""
        rgb = self._hex_to_rgb(hex_color)
        darkened = tuple(int(c * (1 - factor)) for c in rgb)
        return f"#{darkened[0]:02x}{darkened[1]:02x}{darkened[2]:02x}"
    
    def generate_css(self) -> str:
        """Générer CSS complet du design system"""
        css = f"""
/* MATERIAL OASIS 2026 - Design System CSS */
/* Version: {self.version} */
/* Theme: {self.theme} */

:root {{
  /* Colors - Primary */
  --oasis-primary-50: {self.colors['primary']['50'].hex};
  --oasis-primary-100: {self.colors['primary']['100'].hex};
  --oasis-primary-200: {self.colors['primary']['200'].hex};
  --oasis-primary-300: {self.colors['primary']['300'].hex};
  --oasis-primary-400: {self.colors['primary']['400'].hex};
  --oasis-primary-500: {self.colors['primary']['500'].hex};
  --oasis-primary-600: {self.colors['primary']['600'].hex};
  --oasis-primary-700: {self.colors['primary']['700'].hex};
  --oasis-primary-800: {self.colors['primary']['800'].hex};
  --oasis-primary-900: {self.colors['primary']['900'].hex};
  
  /* Typography */
  --oasis-font-family: 'Inter', system-ui, -apple-system, sans-serif;
  --oasis-font-mono: 'JetBrains Mono', 'Fira Code', monospace;
  
  /* Spacing */
  --oasis-space-xs: {self.spacing.xs};
  --oasis-space-sm: {self.spacing.sm};
  --oasis-space-md: {self.spacing.md};
  --oasis-space-lg: {self.spacing.lg};
  --oasis-space-xl: {self.spacing.xl};
  --oasis-space-xxl: {self.spacing.xxl};
  
  /* Shadows */
  --oasis-shadow-sm: {self.shadows['sm'].value};
  --oasis-shadow-md: {self.shadows['md'].value};
  --oasis-shadow-lg: {self.shadows['lg'].value};
  --oasis-shadow-xl: {self.shadows['xl'].value};
  --oasis-shadow-electric: {self.shadows['electric'].value};
  --oasis-shadow-glow: {self.shadows['glow'].value};
  
  /* Animations */
  --oasis-duration-fast: {self.animations['duration']['fast']};
  --oasis-duration-normal: {self.animations['duration']['normal']};
  --oasis-duration-slow: {self.animations['duration']['slow']};
  --oasis-ease-out: {self.animations['easing']['ease_out']};
  --oasis-ease-electric: {self.animations['easing']['electric']};
}}

/* Base Styles */
* {{
  box-sizing: border-box;
}}

body {{
  font-family: var(--oasis-font-family);
  color: {self.semantic_colors['text']['primary']};
  background: {self.colors['background']['50'].hex};
  margin: 0;
  padding: 0;
  line-height: 1.6;
}}

/* Typography Classes */
.oasis-h1 {{ font-size: {self.typography['heading']['h1'].font_size}; font-weight: {self.typography['heading']['h1'].font_weight}; line-height: {self.typography['heading']['h1'].line_height}; }}
.oasis-h2 {{ font-size: {self.typography['heading']['h2'].font_size}; font-weight: {self.typography['heading']['h2'].font_weight}; line-height: {self.typography['heading']['h2'].line_height}; }}
.oasis-h3 {{ font-size: {self.typography['heading']['h3'].font_size}; font-weight: {self.typography['heading']['h3'].font_weight}; line-height: {self.typography['heading']['h3'].line_height}; }}

/* Button Component */
.oasis-btn {{
  padding: 12px 24px;
  border-radius: 8px;
  font-weight: 500;
  cursor: pointer;
  transition: all var(--oasis-duration-normal) var(--oasis-ease-out);
  border: none;
  font-family: inherit;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  text-decoration: none;
}}

.oasis-btn-primary {{
  background: var(--oasis-primary-500);
  color: white;
}}

.oasis-btn-primary:hover {{
  background: var(--oasis-primary-600);
  transform: translateY(-1px);
  box-shadow: var(--oasis-shadow-electric);
}}

.oasis-btn-secondary {{
  background: transparent;
  color: var(--oasis-primary-500);
  border: 1px solid var(--oasis-primary-500);
}}

.oasis-btn-secondary:hover {{
  background: var(--oasis-primary-50);
  border-color: var(--oasis-primary-600);
}}

/* Input Component */
.oasis-input {{
  padding: 12px 16px;
  border: 1px solid {self.semantic_colors['border']['medium']};
  border-radius: 8px;
  font-size: 1rem;
  transition: all var(--oasis-duration-normal) var(--oasis-ease-out);
  background: white;
  width: 100%;
}}

.oasis-input:focus {{
  border-color: var(--oasis-primary-500);
  box-shadow: 0 0 0 3px var(--oasis-primary-100);
  outline: none;
}}

/* Card Component */
.oasis-card {{
  background: white;
  border-radius: 12px;
  box-shadow: var(--oasis-shadow-md);
  padding: 24px;
  transition: all var(--oasis-duration-normal) var(--oasis-ease-out);
}}

.oasis-card-elevated:hover {{
  box-shadow: var(--oasis-shadow-xl);
  transform: translateY(-2px);
}}

.oasis-card-electric {{
  border: 1px solid var(--oasis-primary-200);
  box-shadow: var(--oasis-shadow-electric);
}}

/* Layout Utilities */
.oasis-container {{
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 24px;
}}

.oasis-grid {{
  display: grid;
  gap: 24px;
}}

.oasis-grid-2 {{ grid-template-columns: repeat(2, 1fr); }}
.oasis-grid-3 {{ grid-template-columns: repeat(3, 1fr); }}
.oasis-grid-4 {{ grid-template-columns: repeat(4, 1fr); }}

.oasis-flex {{
  display: flex;
}}

.oasis-flex-center {{
  justify-content: center;
  align-items: center;
}}

.oasis-flex-between {{
  justify-content: space-between;
}}

/* Responsive */
@media (max-width: 767px) {{
  .oasis-container {{ padding: 0 16px; }}
  .oasis-grid-2,
  .oasis-grid-3,
  .oasis-grid-4 {{ grid-template-columns: 1fr; }}
  .oasis-card {{ padding: 16px; }}
}}

/* Animations */
@keyframes electric-pulse {{
  0% {{ box-shadow: 0 0 5px rgba(0, 102, 255, 0.5); }}
  50% {{ box-shadow: 0 0 20px rgba(0, 102, 255, 0.8); }}
  100% {{ box-shadow: 0 0 5px rgba(0, 102, 255, 0.5); }}
}}

.oasis-animate-pulse {{
  animation: electric-pulse 2s infinite;
}}

/* Utility Classes */
.oasis-text-primary {{ color: {self.semantic_colors['text']['primary']}; }}
.oasis-text-secondary {{ color: {self.semantic_colors['text']['secondary']}; }}
.oasis-bg-primary {{ background: var(--oasis-primary-500); }}
.oasis-shadow-electric {{ box-shadow: var(--oasis-shadow-electric); }}
"""
        return css
    
    def generate_theme_config(self) -> Dict[str, Any]:
        """Générer configuration complète du thème"""
        return {
            "name": self.name,
            "version": self.version,
            "theme": self.theme,
            "colors": {name: {intensity: asdict(color) for intensity, color in palette.items()} for name, palette in self.colors.items()},
            "semantic_colors": self.semantic_colors,
            "typography": {category: {size: asdict(typo) for size, typo in styles.items()} for category, styles in self.typography.items()},
            "spacing": asdict(self.spacing),
            "spacing_scale": self.spacing_scale,
            "shadows": {name: asdict(shadow) for name, shadow in self.shadows.items()},
            "animations": self.animations,
            "breakpoints": self.breakpoints,
            "components": self.components
        }
    
    def export_design_tokens(self, format: str = "json") -> str:
        """Exporter les design tokens"""
        tokens = self.generate_theme_config()
        
        if format == "json":
            return json.dumps(tokens, indent=2)
        elif format == "css":
            return self.generate_css()
        else:
            raise ValueError(f"Format non supporté: {format}")

# Instance globale du design system
oasis_design = OasisDesignSystem()

if __name__ == "__main__":
    # Test et génération
    print("🎨 Material Oasis 2026 Design System")
    print(f"Version: {oasis_design.version}")
    print(f"Thème: {oasis_design.theme}")
    
    # Sauvegarder les tokens
    design_tokens = oasis_design.export_design_tokens("json")
    
    # Sauvegarder CSS
    css_content = oasis_design.generate_css()
    
    print("✅ Design system généré avec succès")
    print(f"📊 {len(oasis_design.colors)} palettes de couleurs")
    print(f"🔤 {sum(len(styles) for styles in oasis_design.typography.values())} styles typographiques")
    print(f"📱 {len(oasis_design.components)} composants définis")