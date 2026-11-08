export function renderAplRunnerMarkup(code) {
  const encoded = encodeURIComponent(code || '');
  return `
    <div class="apl-runner" data-lang="apl" data-code="${encoded}">
      <div class="apl-runner-toolbar">
        <div class="apl-runner-toolbar-left">
          <div class="apl-runner-title">APL playground</div>
          <span class="apl-runner-badge">Compile and run via backend</span>
        </div>
        <div class="apl-runner-toolbar-right">
          <button class="apl-runner-button secondary" type="button" data-action="format">Format</button>
          <button class="apl-runner-button" type="button" data-action="run">Run</button>
        </div>
      </div>
      <div class="apl-runner-editor-shell">
        <div class="apl-runner-tabs">
          <span class="apl-runner-tab">main.apl</span>
        </div>
        <div class="apl-runner-editor"></div>
      </div>
      <pre class="apl-runner-output">Ready to run. The browser will POST this code to the APL backend.</pre>
    </div>
  `;
}
