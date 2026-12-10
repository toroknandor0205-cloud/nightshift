extends Node
## Economy system: fuel prices, repair costs, upgrade prices, delivery rewards.

signal transaction(amount: float, reason: String)

const FUEL_PRICE_PER_UNIT := 1.8
const REPAIR_PRICE_PER_POINT := 2.5
const BASE_DELIVERY_REWARD := 25.0

const UPGRADE_COSTS := {
	"engine": [80.0, 160.0, 280.0],
	"tires": [60.0, 120.0, 200.0],
	"suspension": [70.0, 140.0, 240.0],
	"cosmetics": [40.0, 90.0, 150.0]
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func get_fuel_cost(units: float) -> float:
	return units * FUEL_PRICE_PER_UNIT

func buy_fuel(units: float) -> bool:
	var cost := get_fuel_cost(units)
	if GameState.spend_money(cost):
		GameState.fuel = minf(GameState.MAX_FUEL, GameState.fuel + units)
		transaction.emit(-cost, "fuel")
		return true
	return false

func get_repair_cost(points: float) -> float:
	return points * REPAIR_PRICE_PER_POINT

func buy_repair(points: float) -> bool:
	var cost := get_repair_cost(points)
	if GameState.spend_money(cost):
		GameState.repair(points)
		transaction.emit(-cost, "repair")
		return true
	return false

func get_upgrade_cost(upgrade: String) -> float:
	var level: int = GameState.get_upgrade_level(upgrade)
	var costs: Array = UPGRADE_COSTS.get(upgrade, [])
	if level >= costs.size():
		return -1.0
	return float(costs[level])

func buy_upgrade(upgrade: String) -> bool:
	var cost := get_upgrade_cost(upgrade)
	if cost < 0.0:
		return false
	if GameState.spend_money(cost):
		GameState.set_upgrade_level(upgrade, GameState.get_upgrade_level(upgrade) + 1)
		transaction.emit(-cost, "upgrade_%s" % upgrade)
		return true
	return false

func calculate_delivery_reward(base: float, distance_km: float, time_bonus: float = 0.0) -> float:
	var reward := base + distance_km * 4.0 + time_bonus
	var condition_factor := clampf(GameState.condition / 100.0, 0.7, 1.0)
	return reward * condition_factor

func pay_delivery(reward: float) -> void:
	GameState.add_money(reward)
	transaction.emit(reward, "delivery")

func try_emergency_refuel() -> bool:
	if GameState.money < 5.0 and GameState.fuel < 5.0:
		GameState.money += 30.0
		GameState.fuel = 15.0
		transaction.emit(30.0, "emergency_loan")
		return true
	return false
