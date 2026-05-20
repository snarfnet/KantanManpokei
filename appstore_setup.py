"""ASC API: かんたん万歩計 metadata setup"""
import json, time, base64, jwt, requests

KEY_ID = "WDXGY9WX55"
ISSUER_ID = "2be0734f-943a-4d61-9dc9-5d9045c46fec"
KEY_PATH = r"C:\Users\Windows\Downloads\AuthKey_WDXGY9WX55.p8"
BASE = "https://api.appstoreconnect.apple.com/v1"
APP_ID = "6771251939"

with open(KEY_PATH) as f: _key = f.read()
def h():
    now = int(time.time())
    token = jwt.encode({"iss": ISSUER_ID, "iat": now, "exp": now+1200, "aud": "appstoreconnect-v1"}, _key, algorithm="ES256", headers={"kid": KEY_ID})
    return {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}
def api(method, path, **kw):
    return requests.request(method, f"{BASE}{path}", headers=h(), **kw)

# 1. Category
r = api("GET", f"/apps/{APP_ID}/appInfos")
info_id = r.json()["data"][0]["id"]
print(f"Info ID: {info_id}")

api("PATCH", f"/appInfos/{info_id}", json={"data": {"type": "appInfos", "id": info_id,
    "relationships": {"primaryCategory": {"data": {"type": "appCategories", "id": "HEALTH_AND_FITNESS"}}}}})
print("Category: Health & Fitness")

# 2. Content rights
api("PATCH", f"/apps/{APP_ID}", json={"data": {"type": "apps", "id": APP_ID,
    "attributes": {"contentRightsDeclaration": "DOES_NOT_USE_THIRD_PARTY_CONTENT"}}})
print("Content rights: set")

# 3. Privacy URL
r = api("GET", f"/appInfos/{info_id}/appInfoLocalizations")
for loc in r.json()["data"]:
    api("PATCH", f"/appInfoLocalizations/{loc['id']}", json={"data": {
        "type": "appInfoLocalizations", "id": loc["id"],
        "attributes": {"privacyPolicyUrl": "https://snarfnet.github.io/"}}})
    print(f"Privacy ({loc['attributes']['locale']}): set")

# 4. en-US appInfo
r = api("POST", "/appInfoLocalizations", json={"data": {
    "type": "appInfoLocalizations",
    "attributes": {"locale": "en-US", "name": "Simple Pedometer", "privacyPolicyUrl": "https://snarfnet.github.io/"},
    "relationships": {"appInfo": {"data": {"type": "appInfos", "id": info_id}}}}})
print(f"en-US appInfo: {r.status_code}")

# 5. Age rating
r = api("GET", f"/appInfos/{info_id}/ageRatingDeclaration")
if r.status_code == 200:
    ard_id = r.json()["data"]["id"]
    api("PATCH", f"/ageRatingDeclarations/{ard_id}", json={"data": {"type": "ageRatingDeclarations", "id": ard_id,
        "attributes": {
            "horrorOrFearThemes": "NONE", "violenceCartoonOrFantasy": "NONE", "violenceRealistic": "NONE",
            "violenceRealisticProlongedGraphicOrSadistic": "NONE", "sexualContentGraphicAndNudity": "NONE",
            "sexualContentOrNudity": "NONE", "profanityOrCrudeHumor": "NONE", "matureOrSuggestiveThemes": "NONE",
            "alcoholTobaccoOrDrugUseOrReferences": "NONE", "gamblingSimulated": "NONE",
            "medicalOrTreatmentInformation": "NONE", "contests": "NONE", "gunsOrOtherWeapons": "NONE",
            "gambling": False, "lootBox": False, "unrestrictedWebAccess": False,
            "advertising": True, "userGeneratedContent": False, "messagingAndChat": False,
            "parentalControls": False, "healthOrWellnessTopics": True, "ageAssurance": False
        }}})
    print("Age rating: set")

# 6. Version
r = api("GET", f"/apps/{APP_ID}/appStoreVersions?filter[platform]=IOS")
version_id = r.json()["data"][0]["id"]
print(f"Version ID: {version_id}")

api("PATCH", f"/appStoreVersions/{version_id}", json={"data": {
    "type": "appStoreVersions", "id": version_id,
    "attributes": {"copyright": "2026 tokyonasu"}}})

# 7. ja version localization
r = api("GET", f"/appStoreVersions/{version_id}/appStoreVersionLocalizations")
for loc in r.json()["data"]:
    if loc["attributes"]["locale"] == "ja":
        api("PATCH", f"/appStoreVersionLocalizations/{loc['id']}", json={"data": {
            "type": "appStoreVersionLocalizations", "id": loc["id"],
            "attributes": {
                "description": "シニアにやさしいシンプル万歩計。\n\n大きな数字で見やすく、ボタンも最小限。iPhoneを持ち歩くだけで歩数を自動カウントします。\n\n主な機能：\n- 大きな文字で歩数を表示\n- 目標歩数の設定（達成で花丸）\n- 距離とカロリーの概算\n- 1週間の歩数グラフ\n- 歩幅の調整\n\nGPSを使わないので電池が長持ち。毎日歩いて健康に！",
                "keywords": "万歩計,歩数計,シニア,高齢者,健康,ウォーキング,歩数,散歩,シンプル,簡単,大きい文字,運動,カロリー,距離",
                "supportUrl": "https://snarfnet.github.io/",
                "marketingUrl": "https://snarfnet.github.io/"
            }}})
        print("ja version: updated")

# en-US version
r = api("POST", "/appStoreVersionLocalizations", json={"data": {
    "type": "appStoreVersionLocalizations",
    "attributes": {
        "locale": "en-US",
        "description": "A simple, senior-friendly pedometer.\n\nLarge numbers, minimal buttons. Just carry your iPhone and steps are counted automatically.\n\nFeatures:\n- Extra large step count display\n- Daily step goal with celebration\n- Distance and calorie estimates\n- Weekly step chart\n- Adjustable step length\n\nNo GPS needed, saves battery. Walk every day for better health!",
        "keywords": "pedometer,steps,senior,simple,walking,health,fitness,counter,elderly,easy,exercise,calories",
        "supportUrl": "https://snarfnet.github.io/",
        "marketingUrl": "https://snarfnet.github.io/"
    },
    "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})
print(f"en-US version: {r.status_code}")

# 8. Review detail
api("POST", "/appStoreReviewDetails", json={"data": {
    "type": "appStoreReviewDetails",
    "attributes": {
        "contactFirstName": "Tokyo", "contactLastName": "Nasu",
        "contactEmail": "snarfnet@gmail.com", "contactPhone": "+14155550000",
        "demoAccountRequired": False, "demoAccountName": "", "demoAccountPassword": "",
        "notes": "Simple pedometer using CMPedometer. No sign-in required. Step counting works automatically when the user carries their iPhone."
    },
    "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})
print("Review detail: set")

# 9. Free price
pp_data = {"s": APP_ID, "t": "USA", "p": "10000"}
pp_id = base64.b64encode(json.dumps(pp_data, separators=(",", ":")).encode()).decode().rstrip("=")
r = api("POST", "/appPriceSchedules", json={
    "data": {"type": "appPriceSchedules", "relationships": {
        "app": {"data": {"type": "apps", "id": APP_ID}},
        "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
        "manualPrices": {"data": [{"type": "appPrices", "id": "${usa-free}"}]}
    }},
    "included": [{"type": "appPrices", "id": "${usa-free}",
        "attributes": {"startDate": None, "endDate": None},
        "relationships": {
            "territory": {"data": {"type": "territories", "id": "USA"}},
            "appPricePoint": {"data": {"type": "appPricePoints", "id": pp_id}}
        }}]
})
print(f"Free price: {r.status_code}")

print(f"\nDone! App ID: {APP_ID}, Version: {version_id}")
