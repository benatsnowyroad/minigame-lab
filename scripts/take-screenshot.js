#!/usr/bin/env node
/**
 * Take a screenshot of a game using Puppeteer
 * Usage: node scripts/take-screenshot.js <game_name> [url]
 * 
 * If URL not provided, uses: https://minigame-lab.pages.dev/games/<game_name>/index.html
 */

const puppeteer = require('puppeteer');
const path = require('path');
const fs = require('fs');

async function takeScreenshot(gameName, url) {
  const outputDir = path.join(__dirname, '..', 'docs', 'screenshots');
  const outputPath = path.join(outputDir, `game-start-${gameName}.jpg`);
  
  // Ensure output directory exists
  if (!fs.existsSync(outputDir)) {
    fs.mkdirSync(outputDir, { recursive: true });
  }

  console.log(`📸 Taking screenshot of ${gameName}...`);
  console.log(`   URL: ${url}`);
  
  const browser = await puppeteer.launch({
    headless: 'new',
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  });
  
  try {
    const page = await browser.newPage();
    await page.setViewport({ width: 400, height: 700 }); // Mobile portrait
    
    await page.goto(url, { 
      waitUntil: 'networkidle0',
      timeout: 30000 
    });
    
    // Wait a bit for any animations to start
    await new Promise(r => setTimeout(r, 2000));
    
    await page.screenshot({ 
      path: outputPath,
      type: 'jpeg',
      quality: 85
    });
    
    console.log(`   ✅ Saved to: ${outputPath}`);
    return outputPath;
  } finally {
    await browser.close();
  }
}

async function main() {
  const gameName = process.argv[2];
  if (!gameName) {
    console.error('Usage: node take-screenshot.js <game_name> [url]');
    process.exit(1);
  }
  
  const url = process.argv[3] || `https://minigame-lab.pages.dev/games/${gameName}/index.html`;
  
  try {
    await takeScreenshot(gameName, url);
  } catch (err) {
    console.error(`❌ Failed: ${err.message}`);
    process.exit(1);
  }
}

main();
