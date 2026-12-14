"""Plan Marketplace repositories.

HA 2026.11 replaced HACS with the built-in Marketplace, which keeps each
repository under its numeric GitHub id. The state keys repositories by
`owner/repo`, and the plan matches the two by the repository's name,
ignoring case.
"""

from __future__ import annotations

from typing import Any

from hastate.model import Change, Live

MARKETPLACE = "marketplace"

READY_STAGES = ("running",)
"""The Marketplace stages in which the Marketplace takes commands."""

INSTALL_TIMEOUT = 600.0
"""The seconds an install gets to finish. The Marketplace answers only after the files are in place."""

ADD_TIMEOUT = 60.0
"""The seconds the Marketplace gets to add a custom repository, which it fetches from GitHub first."""


def plan_marketplace(want: dict[str, dict[str, Any]], live: Live, prune: bool) -> tuple[list[Change], list[str], list[str]]:
    changes: list[Change] = []
    problems: list[str] = []
    warnings: list[str] = []
    info = live.marketplace_info
    if info is None:
        return changes, ["marketplace: HA has no Marketplace, so the state cannot manage Marketplace repositories"], warnings
    if info.get("disabled_reason") or info.get("stage") not in READY_STAGES:
        return changes, [f"marketplace: the Marketplace is not running (stage {info.get('stage')!r}, disabled because {info.get('disabled_reason')!r})"], warnings

    by_name = {r["full_name"].lower(): r for r in live.marketplace or []}
    adds = False
    for name, spec in want.items():
        address = f"{MARKETPLACE}.{name}"
        repo = by_name.get(name.lower())
        if repo is not None and repo.get("category") != spec["category"]:
            problems.append(f"{address}: the Marketplace lists the repository as {repo.get('category')!r}, not {spec['category']!r}")
            continue
        target = {"name": name, "category": spec["category"], "version": spec["version"], "id": repo and repo["id"]}
        if repo is None or not repo.get("installed"):
            change = Change("create", MARKETPLACE, name, name, {"version": (None, spec["version"])}, target=target)
            if repo is None:
                adds = True
                change.notes.append(f"adds {name} to the Marketplace as a custom {spec['category']} repository")
        elif repo.get("installed_version") != spec["version"]:
            change = Change("update", MARKETPLACE, name, name, {"version": (repo.get("installed_version"), spec["version"])}, target=target)
        else:
            continue
        if spec["category"] == "integration":
            change.notes.append("HA must restart to load the new code")
        changes.append(change)

    if changes and not info.get("warning_accepted"):
        problems.append(
            "marketplace: the user that owns HASS_TOKEN has not accepted the Marketplace warning, so the Marketplace refuses installs; "
            "accept it as that user in Settings > Marketplace"
        )
    if adds and not info.get("github_connected"):
        problems.append("marketplace: adding a custom repository needs a GitHub connection; connect GitHub in Settings > Marketplace")

    entry_domains = {e["domain"] for e in live.config_entries or []}
    for key, repo in by_name.items():
        if not repo.get("installed") or key in {n.lower() for n in want}:
            continue
        if not prune:
            changes.append(Change("unmanaged", MARKETPLACE, repo["full_name"], repo["full_name"]))
            continue
        address = f"{MARKETPLACE}.{repo['full_name']}"
        if repo.get("category") == "integration" and repo.get("domain") in entry_domains:
            problems.append(
                f"{address}: the Marketplace uninstalls an integration only after its config entries are gone; "
                f"delete the {repo['domain']!r} entries first"
            )
            continue
        target = {"id": repo["id"], "custom": repo.get("custom", False), "category": repo.get("category")}
        change = Change("delete", MARKETPLACE, repo["full_name"], repo["full_name"], target=target)
        change.notes.append(f"removes the {repo.get('category')} files from HA")
        changes.append(change)
    return changes, problems, warnings


def restart_needed(changes: list[Change]) -> bool:
    """Report whether CHANGES change integration code, which HA loads only at start."""
    return any(
        c.collection == MARKETPLACE and c.action in ("create", "update", "delete") and (c.target or {}).get("category") == "integration"
        for c in changes
    )


async def find_id(client: Any, name: str) -> str:
    repos = await client.call("marketplace/repositories/list")
    ids = [r["id"] for r in repos if r["full_name"].lower() == name.lower()]
    if len(ids) != 1:
        raise RuntimeError(f"the Marketplace lists {len(ids)} repositories named {name!r}")
    return ids[0]


async def install(client: Any, target: dict[str, Any]) -> None:
    """Install TARGET's version, and add the repository to the Marketplace first when the Marketplace does not know it."""
    repo_id = target.get("id")
    if repo_id is None:
        await client.call("marketplace/repositories/add", repository=target["name"], category=target["category"], wait=ADD_TIMEOUT)
        repo_id = await find_id(client, target["name"])
    await client.call("marketplace/repository/install", repository=repo_id, version=target["version"], wait=INSTALL_TIMEOUT)
    repos = {r["id"]: r for r in await client.call("marketplace/repositories/list")}
    got = repos.get(repo_id, {})
    if not got.get("installed") or got.get("installed_version") != target["version"]:
        raise RuntimeError(f"the Marketplace reports {target['name']} at {got.get('installed_version')!r}, not {target['version']!r}")


async def remove(client: Any, target: dict[str, Any]) -> None:
    """Uninstall TARGET, and drop it from the list when it is a custom repository."""
    await client.call("marketplace/repository/uninstall", repository=target["id"])
    if target.get("custom"):
        await client.call("marketplace/repositories/remove", repository=target["id"])
