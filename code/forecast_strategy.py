"""Strategy pattern: selectable demand forecasting / stock analysis algorithms.

Warehouse AI Inventory System - Lab 6 (design pattern skeleton).
Only the standard library is used, so the file runs anywhere:
    python code/forecast_strategy.py
"""
from __future__ import annotations

from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import Dict, List, Sequence


class ForecastStrategy(ABC):
    """Strategy interface: one algorithm to forecast future demand."""

    name: str = "base"

    @abstractmethod
    def forecast(self, history: Sequence[float], horizon: int) -> List[float]:
        """Return `horizon` forecast values from daily outgoing quantities."""

    @staticmethod
    def _validate(history: Sequence[float], horizon: int) -> None:
        if not history:
            raise ValueError("History must not be empty")
        if horizon <= 0:
            raise ValueError("Horizon must be positive")


class MovingAverageStrategy(ForecastStrategy):
    """Average of the last `window` days; good for stable demand."""

    name = "moving_average"

    def __init__(self, window: int = 7) -> None:
        self.window = window

    def forecast(self, history: Sequence[float], horizon: int) -> List[float]:
        self._validate(history, horizon)
        tail = list(history)[-self.window:]
        value = sum(tail) / len(tail)
        return [round(value, 2)] * horizon


class ExponentialSmoothingStrategy(ForecastStrategy):
    """Simple exponential smoothing; recent days weigh more."""

    name = "exponential_smoothing"

    def __init__(self, alpha: float = 0.4) -> None:
        if not 0 < alpha <= 1:
            raise ValueError("alpha must be in (0, 1]")
        self.alpha = alpha

    def forecast(self, history: Sequence[float], horizon: int) -> List[float]:
        self._validate(history, horizon)
        level = history[0]
        for x in history[1:]:
            level = self.alpha * x + (1 - self.alpha) * level
        return [round(level, 2)] * horizon


class LinearTrendStrategy(ForecastStrategy):
    """Least-squares line through history; good for growing/falling demand."""

    name = "linear_trend"

    def forecast(self, history: Sequence[float], horizon: int) -> List[float]:
        self._validate(history, horizon)
        n = len(history)
        if n == 1:
            return [round(history[0], 2)] * horizon
        mean_x = (n - 1) / 2
        mean_y = sum(history) / n
        num = sum((i - mean_x) * (y - mean_y) for i, y in enumerate(history))
        den = sum((i - mean_x) ** 2 for i in range(n))
        slope = num / den
        intercept = mean_y - slope * mean_x
        return [round(max(0.0, intercept + slope * (n + k)), 2) for k in range(horizon)]


@dataclass
class StockAnalysis:
    """Result returned to the AI chatbot / reports screen."""

    strategy: str
    forecast: List[float]
    days_of_cover: float
    reorder_needed: bool


class ForecastContext:
    """Context: uses a strategy without knowing which algorithm it is."""

    def __init__(self, strategy: ForecastStrategy) -> None:
        self._strategy = strategy

    def set_strategy(self, strategy: ForecastStrategy) -> None:
        self._strategy = strategy

    def analyze(self, history: Sequence[float], current_stock: float,
                horizon: int = 7, safety_days: int = 3) -> StockAnalysis:
        values = self._strategy.forecast(history, horizon)
        daily = sum(values) / len(values)
        cover = float("inf") if daily == 0 else round(current_stock / daily, 1)
        return StockAnalysis(
            strategy=self._strategy.name,
            forecast=values,
            days_of_cover=cover,
            reorder_needed=cover < safety_days + horizon,
        )


STRATEGIES: Dict[str, ForecastStrategy] = {
    s.name: s
    for s in (MovingAverageStrategy(), ExponentialSmoothingStrategy(), LinearTrendStrategy())
}


def get_strategy(name: str) -> ForecastStrategy:
    """Select a strategy by name (e.g. from the 06-ai-forecast screen)."""
    try:
        return STRATEGIES[name]
    except KeyError:
        raise ValueError(f"Unknown strategy: {name}") from None


if __name__ == "__main__":
    daily_out = [12, 15, 11, 14, 18, 20, 17, 19, 22, 21]
    ctx = ForecastContext(get_strategy("moving_average"))
    for key in STRATEGIES:
        ctx.set_strategy(get_strategy(key))
        print(ctx.analyze(daily_out, current_stock=120))
