"""Map source dataset folder names onto the canonical taxonomy.

Why this is its own module
--------------------------
This is the single most error-prone step in the whole pipeline. Source datasets
disagree on naming ("Tomato___Late_blight" vs "Tomato leaf late blight" vs
"late blight"), and a wrong mapping produces a model that trains happily to a
high accuracy while being quietly, systematically wrong.

The rule enforced here: **never guess silently.** A folder either matches an
explicit alias, or it lands in the unmapped report and is skipped. Fuzzy
suggestions are offered to the human, never applied automatically.
"""

from __future__ import annotations

import difflib
import re
from dataclasses import dataclass
from typing import Dict, List, Optional, Tuple

from src.config import SourceSpec, Taxonomy
from src.utils.logging import get_logger

log = get_logger(__name__)

_NORMALISE_RE = re.compile(r"[^a-z0-9]+")


def normalise(text: str) -> str:
    """Lowercase and strip every separator so naming style stops mattering.

    >>> normalise("Corn_(maize)___Common_rust_")
    'cornmaizecommonrust'
    """
    return _NORMALISE_RE.sub("", text.lower())


@dataclass
class MatchResult:
    folder: str
    class_name: Optional[str]
    matched_alias: Optional[str] = None
    suggestions: Tuple[str, ...] = ()

    @property
    def ok(self) -> bool:
        return self.class_name is not None


class TaxonomyMatcher:
    """Resolves a raw folder name to a canonical class name."""

    def __init__(self, taxonomy: Taxonomy):
        self.taxonomy = taxonomy
        # normalised alias -> canonical class name
        self._alias_index: Dict[str, str] = {}
        for class_name, spec in taxonomy.classes.items():
            self._register(class_name, class_name)
            for alias in spec.aliases:
                self._register(alias, class_name)

    # ------------------------------------------------------------------ #
    def _register(self, alias: str, class_name: str) -> None:
        key = normalise(alias)
        if not key:
            return
        existing = self._alias_index.get(key)
        if existing and existing != class_name:
            raise ValueError(
                f"Alias collision: '{alias}' maps to both '{existing}' and "
                f"'{class_name}'. Aliases must be unique after normalisation."
            )
        self._alias_index[key] = class_name

    # ------------------------------------------------------------------ #
    def match(self, folder: str, source: SourceSpec) -> MatchResult:
        """Resolve one folder name for one source dataset."""

        # A source can pin every folder to one class (e.g. the negatives dir).
        if source.force_class:
            return MatchResult(folder, source.force_class, "force_class")

        key = normalise(folder)

        # 1. Direct alias hit.
        if key in self._alias_index:
            return self._accept(folder, self._alias_index[key], folder, source)

        # 2. Single-crop datasets often omit the crop prefix ("Brown Spot").
        #    Retry with the crop hint prepended.
        if source.crop_hint:
            hinted = normalise(f"{source.crop_hint} {folder}")
            if hinted in self._alias_index:
                return self._accept(
                    folder, self._alias_index[hinted], f"{source.crop_hint} {folder}",
                    source)
            # Also try the canonical "crop___disease" shape directly.
            canonical = f"{source.crop_hint}___{_snake(folder)}"
            if canonical in self.taxonomy.classes:
                return self._accept(folder, canonical, canonical, source)

        # 3. No match. Offer suggestions to the human, do not apply them.
        return MatchResult(folder, None, None, self._suggest(key))

    # ------------------------------------------------------------------ #
    def _accept(self, folder: str, class_name: str, alias: str,
                source: SourceSpec) -> MatchResult:
        """Apply source-level restrictions before accepting a match."""
        if class_name not in self.taxonomy.classes:
            # Class exists in the alias table but its crop is disabled.
            return MatchResult(folder, None, None, ())

        if source.restrict_to_crop:
            crop = self.taxonomy.crop_of(class_name)
            if crop != source.restrict_to_crop and crop != "_none":
                log.debug("Rejected '%s' -> %s (source restricted to %s)",
                          folder, class_name, source.restrict_to_crop)
                return MatchResult(folder, None, None, ())

        return MatchResult(folder, class_name, alias)

    # ------------------------------------------------------------------ #
    def _suggest(self, key: str, n: int = 3) -> Tuple[str, ...]:
        close = difflib.get_close_matches(key, self._alias_index.keys(),
                                          n=n, cutoff=0.55)
        return tuple(dict.fromkeys(self._alias_index[c] for c in close))


def _snake(text: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", text.lower()).strip("_")


def format_unmapped_report(results: List[MatchResult],
                           source_name: str) -> str:
    """Human-readable report of folders that failed to map."""
    unmapped = [r for r in results if not r.ok]
    if not unmapped:
        return f"  [{source_name}] all folders mapped cleanly."

    lines = [f"  [{source_name}] {len(unmapped)} unmapped folder(s):"]
    for r in unmapped:
        if r.suggestions:
            lines.append(f"    - {r.folder!r}  ->  did you mean: "
                         f"{', '.join(r.suggestions)}?")
        else:
            lines.append(f"    - {r.folder!r}  ->  no close match "
                         f"(likely a crop you disabled -- safe to ignore)")
    lines.append("    Add the correct alias to configs/taxonomy.yaml, "
                 "or leave it to skip the folder.")
    return "\n".join(lines)
