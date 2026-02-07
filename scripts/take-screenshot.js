#!/usr/bin/env node
/**
 * Take a screenshot of a game using Puppeteer
 * Usage: node scripts/take-screenshot.js <game_name> [url]
 * 
 * If URL not provided, uses localhost:9002 (start server first)
 * Live site: https://minigame-lab.bencollins2.workers.dev/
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
    console.error('Note: If no URL provided, defaults to localhost:9002. Start server first:');
    console.error('  python3 -m http.server 9002 --directory docs');
    process.exit(1);
  }
  
  // Default to localhost - pipeline should start server before calling
  const url = process.argv[3] || `http://localhost:9002/games/${gameName}/index.html`;
  
  try {
    await takeScreenshot(gameName, url);
  } catch (err) {
    console.error(`❌ Failed: ${err.message}`);
    process.exit(1);
  }
}

main();
