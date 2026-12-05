.PHONY: help preview render sync-aboutme sync-notes sync-blog clean check

# Load repo-local .env (e.g. OBSIDIAN_VAULT_NOTES) and export to recipes.
-include .env
export

help:
	@echo "Targets:"
	@echo "  make preview       Render once, then start the live preview server"
	@echo "  make render        Build the site to _site/ and exit"
	@echo "  make sync-aboutme  Fetch the GitHub profile README, then clean + render"
	@echo "  make sync-notes    Mirror \$$OBSIDIAN_VAULT_NOTES into notes/ + convention report (no render)"
	@echo "  make sync-blog     Mirror \$$OBSIDIAN_VAULT_BLOG into blog/posts/ + convention report (no render)"
	@echo "  make clean         Remove build outputs (_site/, .quarto/)"
	@echo "  make check         Run q2 check for environment diagnostics"

# Pulls the profile README, busts q2's incremental cache so the
# {{< include >}}'d about-me changes take effect, then re-renders.
sync-aboutme: clean
	./scripts/fetch-aboutme.sh
	$(MAKE) render

# Mirrors notes from Obsidian, regenerates the sidebar + gallery, busts
# Quarto's incremental cache, and prints the convention report. Does NOT
# render — read the report, fix any flagged files in Obsidian, re-run to
# re-check, then `make preview` / `make render` to build.
sync-notes: clean
	./scripts/sync_notes.py --report

# Mirrors blog posts from Obsidian, regenerates the blog sidebar + intro, busts
# Quarto's cache, and prints the convention report. Does NOT render — read the
# report, fix any flagged posts in Obsidian, then `make preview` / `make render`.
sync-blog: clean
	./scripts/sync_blog.py --report

# --static: a real q2 render served from _site/, like Quarto 1's preview. The
# default live preview renders in the browser from a synced copy of the
# project that lacks assets/filters/*.lua, so every page fails there.
preview:
	./scripts/sync_notes.py
	./scripts/sync_blog.py
	uv run q2 preview --static

render:
	./scripts/sync_notes.py
	./scripts/sync_blog.py
	uv run q2 render

clean:
	rm -rf _site .quarto

check:
	uv run q2 check
