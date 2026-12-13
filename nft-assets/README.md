# Our NFT • #1–#10

[မူရင်း Test Moons ပုံများနှင့် metadata](https://github.com/yubrew/test-nft/tree/a9cc2fe65f98a360805d096a2f3da22b8602da5e) ကို yubrew ၏ test-nft project မှ ရယူထားသည်။ မူရင်း Apache License 2.0 ကို [LICENSE](LICENSE) တွင် ဖတ်နိုင်သည်။

## ဖိုင်များ

- `images/1.png` မှ `images/10.png` အထိ 1000 × 1000 pixel PNG ပုံ ၁၀ ပုံသည် မူရင်းအတိုင်းဖြစ်သည်။
- `metadata/1` မှ `metadata/10` အထိ ဖိုင် ၁၀ ဖိုင်သည် JSON ဖြစ်သည်။ OpenZeppelin ERC721 က token ID ကိုသာ ဆက်ထည့်သဖြင့် ဖိုင်အမည်တွင် `.json` မပါပါ။
- `name` နှင့် `image` ကို Our NFT အတွက် ပြင်ဆင်ပြီး `description` တွင် မူရင်းပိုင်ရှင်ကို ဖော်ပြထားသည်။ `edition`, `dna`, `date` နှင့် `attributes` တို့ကို ထိန်းသိမ်းထားသည်။

## IPFS အတွက် ပြင်ဆင်ထားသောဖိုင်များ

| CAR ဖိုင် | Folder CID |
|---|---|
| `images.car` | `bafybeibukwrbtoz5sxjttqlyv62ctg7mpzv3su2kegpuvxh37osofcyqei` |
| `metadata.car` | `bafybeid7g6m26pqjxepgywj2ukaoswm3khr7co6lyjwumhhjz5sqyht3ru` |

ပုံနှင့် metadata ကို သီးခြား folder နှစ်ခုအဖြစ် ထည့်ထားသည်။ CID နှစ်ခုကို စက်ထဲတွင် တွက်ထားပြီး အင်တာနက်ပေါ် မတင်ရသေးပါ။ IPFS မှာ အသုံးပြုရန် CAR နှစ်ဖိုင်လုံးကို import လုပ်ပြီး pin ထားပါ။ Kubo ကို ပြင်ဆင်ပြီးသားဆိုလျှင် project root မှာ အောက်ပါ command ကို သုံးနိုင်သည်။

```powershell
ipfs dag import --pin-roots=true ./nft-assets/images.car ./nft-assets/metadata.car
```

အခြားသူများကြည့်နိုင်ရန် IPFS node ကို online ထားပါ သို့မဟုတ် CID နှစ်ခုလုံးကို ဆက်လက်သိမ်းပေးမည့် pinning service အသုံးပြုပါ။ [Kubo လမ်းညွှန်](https://docs.ipfs.tech/reference/kubo/cli/#ipfs-dag-import)

## OurNFT.sol မှာ ချိတ်ဆက်ရန်

`OurNFT` contract ၏ နောက်ဆုံးပိတ်ကွင်းမတိုင်မီ ဒီ function ကို ထည့်နိုင်သည်။

```solidity
function _baseURI() internal pure override returns (string memory) {
    return "ipfs://bafybeid7g6m26pqjxepgywj2ukaoswm3khr7co6lyjwumhhjz5sqyht3ru/";
}
```

NFT #1 ကို mint လုပ်ပြီးနောက် `tokenURI(1)` က `ipfs://bafybeid7g6m26pqjxepgywj2ukaoswm3khr7co6lyjwumhhjz5sqyht3ru/1` ကို ပြန်ပေးမည်။ ထို JSON ၏ `image` က `ipfs://bafybeibukwrbtoz5sxjttqlyv62ctg7mpzv3su2kegpuvxh37osofcyqei/1.png` ကို ညွှန်းမည်။

**လောလောဆယ် ID 1–10 အတွက်သာ ပြင်ဆင်ထားသည်။** မူလ contract ၏ `MAX_SUPPLY` သည် 1000 ဖြစ်သည်။ ဖိုင်ထပ်ထည့်ပါက folder CID ပြောင်းမည်။ ဒီနမူနာတွင် URI ကို အသေသတ်မှတ်ထားသဖြင့် အပြည့်အစုံ ထုတ်ဝေမည့် contract ကို deploy မလုပ်မီ ဖိုင်စာရင်းနှင့် CID ကို အပြီးသတ်ပါ။

