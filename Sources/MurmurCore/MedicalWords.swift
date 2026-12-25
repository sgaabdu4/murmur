/// Medicine names come from RxNorm, by the U.S. National Library of Medicine.
enum MedicalWords {
    static let general = """
        Acinetobacter Aspergillus Campylobacter Candida Chlamydia Clostridioides Cryptococcus Enterococcus Escherichia Haemophilus Helicobacter Klebsiella
        Legionella Mycoplasma Neisseria Pseudomonas Salmonella Shigella Staphylococcus Streptococcus ablation abscess acetabular acetabulum achalasia acidosis
        acromegaly acute adenocarcinoma adenoidectomy adenomyosis adrenal aeruginosa aetiology afebrile agoraphobia alanine albumin albuminuria aldosterone
        alkalosis allodynia alopecia alveolar amblyopia amenorrhoea aminoglycoside aminotransferase amniocentesis amputation amylase amyloidosis anaemia
        anaesthesia anaesthetic analgesia analgesic anaphylactic anaphylaxis anastomosis anechoic aneurysm angina angioedema angiogram angiography angioplasty
        ankylosing anorectal anorexia anosmia antenatal anterior anteroposterior antibiotic antibiotics antibodies antibody anticoagulant anticoagulation
        anticonvulsant antidepressant antiemetic antiepileptic antifungal antigen antihistamine antihypertensive antinuclear antiplatelet antipsychotic
        antipyretic antispasmodic antiviral antral anuria anxiety aorta aortic aphasia apnoea appendicectomy appendicitis areflexia arrhythmia arterial
        arteriovenous arteritis arthralgia arthritis arthrocentesis arthrodesis arthroplasty arthroscopic arthroscopy asbestosis ascites aspartate asthma
        astigmatism asymptomatic ataxia atelectasis atherectomy atherosclerosis atrial atrophic atrophy aureus auscultation autism autoimmune axilla
        azoospermia bacteraemia bacteriuria balanitis basophil benign benzodiazepine benzodiazepines bicarbonate bigeminy biguanide bilateral biliary
        bilirubin biopsy bipolar bladder blepharitis brachial bradycardia bradykinesia bradypnoea bronchial bronchiectasis bronchiolitis bronchitis
        bronchodilator bronchogram bronchoscopy bronchus brucellosis bursitis cachexia caecum caesarean calcaneal calcaneus calcification calcium candidiasis
        capsulitis carbuncle carcinoma cardiogenic cardiolipin cardiology cardiomegaly cardiomyopathy cardiothoracic cardioversion carotid carpal cataract
        catheter catheterisation cauda cavitation cellulitis cephalosporin cephalosporins cerebellar cerebellum cerebral cerebrospinal cerebrovascular
        cervical cervicitis cervix chalazion cheilitis chemotherapy chikungunya chloride cholangiocarcinoma cholangiopancreatography cholangitis
        cholecystectomy cholecystitis choledocholithiasis cholelithiasis cholestasis cholesteatoma chondrocalcinosis chorea chorionic chronic circumcision
        cirrhosis claudication clavicle clonus coagulopathy coccyx cochlear coeliac colectomy colitis colonoscopy colorectal colostomy colposcopic colposcopy
        colposuspension comorbidities complement compulsive computed congenital conjunctivitis consolidation constipation contagiosum contraindicated contrast
        cornea corneal coronary cortical corticomedullary corticosteroid corticosteroids cortisol costochondral costochondritis costophrenic craniectomy
        craniotomy creatine creatinine crepitations cruciate cryptorchidism culture cyanosis cystitis cystoscopy cystostomy cytology cytomegalovirus
        debridement defibrillator deficiency degenerative dehydrogenase delirium dementia demyelinating demyelination dengue densitometry depressive
        dermatitis dermatology diabetes dialysis diarrhoea diastolic differential difficile diphtheria diplopia discectomy dislocation dissection distal
        diuretic diverticulitis diverticulosis duodenal duodenitis duodenum dysarthria dyskinesia dyslexia dyslipidaemia dysmenorrhoea dyspareunia dyspepsia
        dysphagia dysphasia dysphonia dysplasia dysplastic dyspnoea dystonia dysuria ecchymosis echocardiogram echocardiography echogenic eclampsia ectopic
        eczema effusion ejection electrocardiogram electroencephalogram electrolyte electrolytes electromyography electrophoresis embolisation embolism
        emphysema empyema encephalitis encephalopathy endarterectomy endocardial endocarditis endocrinology endometrial endometriosis endometrium endoscopic
        endoscopy endovascular enhancement enterostomy eosinophil eosinophilia epicardial epicondylitis epididymitis epigastric epiglottitis epilepsy
        episiotomy epistaxis equina eructation erythema erythematosus erythematous erythrocyte erythropoietin ethmoid exacerbation excision externa
        fasciculation fasciitis febrile femoral femur ferritin fibrillation fibrinogen fibroadenoma fibroid fibromyalgia fibrosis fibula fibular filtration
        fissure fistula fixation fluoroquinolone flutter follicle folliculitis foraminotomy fraction fracture frontal fundoplication fundoscopy furuncle
        gadolinium galactorrhoea galactosaemia gastrectomy gastric gastritis gastrocnemius gastroenteritis gastroenterology gastrointestinal gastroscopy
        gastrostomy gestational gingivitis glaucoma glioblastoma glioma glomerular glomerulonephritis glossitis gluteal glycosuria goitre gonadotropin
        gonorrhoea granulomatosis gravidarum gravis gynaecology gynaecomastia haematemesis haematochezia haematocrit haematological haematology haematoma
        haematuria haemochromatosis haemodialysis haemodynamic haemoglobin haemogram haemophilia haemoptysis haemorrhage haemorrhagic haemorrhoid
        haemorrhoidectomy haemorrhoids haemothorax halitosis hallucinations hamstring hemicolectomy hemiparesis hemiplegia hemithorax hepatectomy hepatic
        hepatitis hepatobiliary hepatomegaly hepatosplenomegaly hereditary hernia herpes heterogeneous hidradenitis hilar hirsutism histopathology homogeneous
        humeral humerus hydrocele hydrocephalus hydronephrosis hyperactivity hyperalgesia hypercalcaemia hypercapnia hypercholesterolaemia hyperdense
        hyperechoic hyperemesis hyperglycaemia hyperhidrosis hyperintense hyperkalaemia hyperkeratosis hyperlipidaemia hypermetropia hypernatraemia
        hyperparathyroidism hyperpigmentation hyperplasia hyperplastic hyperprolactinaemia hyperreflexia hypersensitivity hypertension hyperthyroidism
        hypertonia hypertriglyceridaemia hypertrophic hypertrophy hyperuricaemia hypocalcaemia hypodense hypoechoic hypoglycaemia hypogonadism hypointense
        hypokalaemia hypomagnesaemia hyponatraemia hypoparathyroidism hypophosphataemia hypopituitarism hypoplastic hypotension hypothalamus hypothyroidism
        hypotonia hypoxaemia hypoxia hysterectomy hysterosalpingography hysteroscopy iatrogenic ichthyosis idiopathic ileal ileostomy ileum ileus iliac
        immunoglobulin immunosuppressant immunosuppressive immunotherapy impetigo incontinence infarct infarction infection infertility infiltrate infiltrates
        inflammation inflammatory influenzae infraclavicular infraspinatus inguinal inotrope insomnia intermittent interstitial intertrigo intolerance
        intracerebral intracranial intradermal intragastric intramuscular intraocular intraoperative intraperitoneal intrathecal intrauterine intravenous
        intraventricular intubation intussusception iridotomy iritis ischaemia ischaemic isoechoic jaundice jejunal jejunostomy jejunum jugular keratitis
        keratoacanthoma keratoplasty keratosis kernicterus ketoacidosis ketonuria kinase kyphoplasty kyphosis labyrinthitis laminectomy laminotomy
        laparoscopic laparoscopy laparotomy laryngeal laryngitis lateral laxative leiomyoma leptospirosis lesion lethargy leucocyte leucocytosis leucopenia
        leucorrhoea leukaemia leukomalacia lichen lichenification ligament lipase lipoprotein lithotomy lithotripsy lobectomy lobulated lordosis lucency
        lumbar lumpectomy lupus luteinising lymphadenitis lymphadenopathy lymphangitis lymphatic lymphocyte lymphocytosis lymphoma lymphopenia macrolide
        macular maculopapular maculopathy magnesium magnetic malaise malar malaria malignancy malignant malleolus mammogram mandibular mastectomy mastitis
        mastoid mastoidectomy maxillary measles media medial mediastinal mediastinum medullary melaena melanoma melasma mellitus membrane meningioma
        meningitis meniscal meniscus menopause menorrhagia mesenteric mesentery mesothelioma metacarpal metaplasia metastases metastasis metastatic metatarsal
        metrorrhagia microalbuminuria microcalcification migraine miliaria miscarriage mitral molluscum monocyte multidisciplinary multiple mumps myalgia
        myasthenia myeloma myelopathy myocardial myocarditis myocardium myomectomy myometrium myopia myositis narcolepsy nasopharyngeal nebuliser necrosis
        necrotic necrotising neonatal neoplasm neoplastic nephrectomy nephritis nephrocalcinosis nephrolithiasis nephrology nephropathy nephrosclerosis
        nephrostomy nephrotic neuralgia neurology neuropathic neuropathy neutropenia neutrophil neutrophils nocturia nodosa nodular nystagmus obesity
        obsessive obstetrics obstruction obstructive occipital occlusion occlusive odynophagia oedema oedematous oesophageal oesophagitis
        oesophagogastroduodenoscopy oesophagus oestradiol oestrogen oligohydramnios oligomenorrhoea oligospermia oliguria omentum oncology onychomycosis
        oophorectomy opacification opacity ophthalmology opioid optic orchitis oropharyngeal orthopaedics orthopnoea osteoarthritis osteomyelitis osteopenia
        osteophyte osteoporosis osteosynthesis osteotomy otalgia otitis otolaryngology otorrhoea ovarian pacemaker paediatric paediatrics palpation
        palpitations pancreatic pancreatitis pancytopenia pansystolic papilloedema papule paracentesis paraesthesia paralysis paraplegia parathyroid
        parenchyma parenchymal paresis paresthesiae parietal parkinsonism parotid patella patellar pathology pathophysiology pemphigoid pemphigus penicillin
        percussion percutaneous perforation pericardial pericarditis pericardium perihilar perinatal perineal perineum periodontitis perioperative peritoneal
        peritonitis periumbilical periventricular persistent pertussis petechiae phacoemulsification phalangeal phalanx pharyngeal pharyngitis phenylketonuria
        phimosis phlebitis phonophobia phosphatase phosphate photophobia physiotherapy pituitary pityriasis placenta plantar planus plasmapheresis platelets
        plegia pleural pleurisy pneumonectomy pneumonia pneumoniae pneumonitis pneumothorax polyangiitis polyarteritis polycystic polycythaemia polyhydramnios
        polymyalgia polyp polypectomy polyuria popliteal porphyria portal posterior posteroanterior postnatal postoperative postpartum postprandial potassium
        praevia preeclampsia pregnancy preoperative presyncope procalcitonin proctitis progesterone prognosis progressive prolactin prophylaxis prostate
        prostatectomy prostatic prostatitis proteinuria prothrombin provisional proximal pruritus psoriasis psychosis pterygium ptosis purpura pustule
        pyelonephritis pylori pyloric pyometra pyrexia pyuria quadriceps quadriplegia radial radiculopathy radiograph radiotherapy radius rectal rectosigmoid
        recurrent refractory regurgitation relapse remission renal resistant resonance reticulocyte reticulonodular retina retinal retinopathy retrograde
        retroperitoneal retrosternal rhabdomyolysis rheumatica rheumatoid rheumatology rhinitis rhinosinusitis rhonchi rigidity rigors rosacea rotator
        rotavirus rubella sacral sacroiliac salpingectomy salpingitis saphenous sarcoidosis sarcoma scabies scapula schistosomiasis schizophrenia sciatica
        scintigraphy scleroderma sclerosis sclerotherapy scoliosis sedation sedative seizure sensitivity sepsis septal septation septicaemia septoplasty
        serology sialadenitis sigmoidoscopy silicosis sinusitis sleepiness sodium somnolence spasticity sphenoid sphincterotomy spiculated spirometry
        splenectomy splenic splenomegaly spondylitis spondylolisthesis spondylosis statin steatosis stenosis stenotic stent sternum stomatitis strabismus
        stridor stroke subarachnoid subclavian subcutaneous subdural sublingual subluxation submandibular subscapularis substernal sulfonylurea
        supplementation suppurativa supraclavicular suprapubic supraspinatus supraventricular symptomatic syncope synovitis syphilis syringomyelia systolic
        tachycardia tachypnoea tamponade tarsal temporal tenderness tendinitis tendinopathy tendon testicular testosterone tetanus thalamus thalassaemia
        thoracentesis thoracic thoracotomy thrombectomy thrombin thrombocytopenia thrombocytosis thrombolysed thrombolysis thrombophlebitis thromboplastin
        thrombosis thyroid thyroidectomy thyroiditis thyrotoxicosis thyrotropin tibia tibial tinea tinnitus tolerant tomography tonometry tonsillectomy
        tonsillitis toxoid toxoplasmosis trabeculectomy trachea tracheal tracheostomy transabdominal transaminase transcutaneous transferase transferrin
        transoesophageal transthoracic transurethral transvaginal tremor tricuspid trigeminal triglycerides triiodothyronine trochanter trochanteric troponin
        tubectomy tuberculosis tubulointerstitial tunnel tympanic tympanoplasty typhoid ulcer ulnar ultrasonography ultrasound umbilical unilateral uraemia
        ureter ureteric ureteroscopy ureterostomy urethra urethral urethritis urolithiasis urology urticaria uterine uveitis vaginal vaginitis vaginosis
        valvuloplasty varicella varices varicocele varicocelectomy varicose vascular vasculitis vasectomy vasodilator vasopressor venous ventilation
        ventricular ventriculoperitoneal versicolor vertebra vertebral vertebroplasty vertigo vesical vesicle vestibular vitamin vitiligo vitrectomy vitreous
        volvulus vulval vulvovaginitis wheeze xerosis xerostomia zoster zygomatic
        """.split(whereSeparator: \.isWhitespace).map(String.init)

    static let drugs = """
        Abilify Allegra Aricept Asthalin Ativan Atrovent Augmentin Avamys Azithral Bactrim Becosules Betadine Betnovate Brilinta Budecort Buscopan Calpol
        Canesten Cellcept Cialis Cipralex Ciproxin Clarityn Clavam Clexane Clozaril Combiflam Crestor Crocin Daktacort Dermovate Diflucan Digene Dulcolax
        Ecosprin Eliquis Eltroxin Enbrel Entresto Epilim Eumovate Ferinject Flagyl Flixotide Foracort Forxiga Fosamax Galvus Gaviscon Gelusil Glucophage
        Glycomet Humalog Humira Imodium Imuran Januvia Jardiance Keppra Klaricid Lamictal Lamisil Lantus Levemir Lexapro Lipitor Lyrica Macrobid Madopar
        Meftal Montair Mounjaro Movicol Nasonex Neoral Neurobion Nexium Novorapid Nurofen Ozempic Pantocid Piriton Plaquenil Plavix Prograf Prolia Prozac
        Pulmicort Remicade Rhinocort Risperdal Roaccutane Rocephin Saxenda Septrin Seretide Seroquel Seroxat Shelcal Sinemet Singulair Spiriva Symbicort
        Tamiflu Tazocin Tegretol Telfast Thyronorm Topamax Tresiba Valium Valtrex Ventolin Viagra Volini Voltaren Voltarol Wegovy Xarelto Zantac Zerodol
        Zinnat Zithromax Zoladex Zoloft Zovirax Zyprexa Zyrtec abacavir abaloparatide abatacept abemaciclib abrocitinib acalabrutinib acarbose acebutolol
        aceclofenac aceglutamide acepromazine acetazolamide acetoin acetonide aciclovir acyclovir adalimumab adefovir adrenaline aducanumab afatinib
        aflibercept alafenamide alanylglutamine albendazole albuterol alcaftadine alclometasone alectinib alemtuzumab alendronate alendronic alfentanil
        alfuzosin alginate alirocumab allantoin allopurinol almotriptan alogliptin alosetron alpelisib alprazolam amantadine ambrisentan ambroxol amcinonide
        amdinocillin aminopentamide aminopromazine aminopropazine amiodarone amitriptyline amivantamab amlodipine amobarbital amoxapine amoxicillin
        amphetamine ampicillin amprenavir anakinra anidulafungin anifrolumab ansuvimab apalutamide apitegromab apixaban apomorphine apraclonidine aprocitentan
        arformoterol argipressin aripiprazole articaine asciminib asenapine aspart aspirin atacicept atazanavir atenolol atezolizumab atogepant atoltivimab
        atomoxetine atorvastatin atracurium atrasentan avanafil avapritinib avelumab avibactam avutometinib axatilimab axitinib azacitidine azelastine
        azilsartan azithromycin baloxavir baricitinib basiliximab beclometasone beclomethasone belantamab belatacept belimumab benazepril bendamustine
        bendroflumethiazide benphothiamine benralizumab benzgalantamine benzhydrocodone benznidazole benzocaine benzphetamine benzylpenicillin bepotastine
        besifloxacin betahistine betamethasone betaxolol bevacizumab bexagliflozin bezafibrate bezlotoxumab bicalutamide bictegravir bilastine bimekizumab
        binimetinib bisabolol bisacodyl bisoprolol bleomycin blinatumomab bosentan bosutinib brentuximab brepocitinib brexanolone brexpiprazole brigatinib
        brimonidine brincidofovir brinzolamide brivaracetam brodalumab brolucizumab bromfenac bromhexine bromide brompheniramine budesonide bupivacaine
        buprenorphine burosumab buserelin busulfan butoconazole butylscopolamine cabazitaxel cabotegravir cabozantinib calamine caldiamide canagliflozin
        canakinumab candesartan cangrelor capecitabine caplacizumab capmatinib captopril carbamate carbamazepine carbamide carbidopa carbimazole carbinoxamine
        carboplatin carboxamide cariprazine carmustine carprofen carteolol carvedilol caspofungin cefaclor cefadroxil cefalexin cefazolin cefdinir cefepime
        cefiderocol cefixime cefoperazone cefotaxime cefotetan cefoxitin cefpodoxime cefprozil ceftaroline ceftazidime ceftiofur ceftobiprole ceftolozane
        ceftriaxone cefuroxime celecoxib cemdisiran cemiplimab cenobamate ceramide ceritinib certolizumab cetirizine cetrorelix cetuximab chloroprocaine
        chloroquine chlorothiazide chlorphenamine chlorpheniramine chlorpromazine chlorthalidone cholamide cholecalciferol cholesterol cholestyramine
        ciclesonide ciclosporin cidofovir cilastatin cilnidipine cimetidine cinnarizine ciprofloxacin cisatracurium cisplatin citalopram clarithromycin
        clemastine clesrovimab clevidipine climbazole clindamycin clobetasol clocortolone clodronate clomipramine clonazepam clonidine clopidogrel
        clotrimazole clozapine co-amoxiclav co-beneldopa co-careldopa co-codamol co-dydramol co-trimoxazole cobamamide cobimetinib codeine colchicine
        colecalciferol concizumab conivaptan copanlisib cortisone cosibelimab crizanlizumab crizotinib crospovidone crovalimab cyanocobalamin cyclizine
        cyclophosphamide cyproheptadine cysteamine dabigatran dabrafenib dacarbazine dacomitinib dactinomycin dalteparin dapagliflozin dapiprazole dapsone
        daptomycin daratumumab darolutamide darunavir dasatinib datopotamab daunorubicin decitabine decylamine defactinib deferoxamine deflazacort degarelix
        dehydrocholesterol delafloxacin delgocitinib demeclocycline denosumab depemokimab deracoxib deruxtecan desipramine desloratadine deslorelin
        desmopressin desogestrel desonide desoximetasone deucravacitinib deuruxolitinib deutetrabenazine dexamethasone dexbrompheniramine dexchlorpheniramine
        dexlansoprazole dextroamphetamine dextromethorphan diamorphine diazepam dibucaine dichlorphenamide diclofenac dicloxacillin diethanolamide
        diethylcarbamazine diethylenetriamine diflorasone digoxin dihydrocodeine dihydroergotamine diisopropanolamide diisopropanolamine diisopropylamine
        diketopiperazine diltiazem dimethylacetamide dimethylaminopropylamine dimethylhydantoin dinutuximab diphenhydramine disopyramide ditetracycline
        dobutamine docetaxel docusate dolasetron dolutegravir domperidone donanemab dopamine doravirine dorzolamide dostarlimab doxazosin doxofylline
        doxorubicin doxycycline doxylamine droperidol droxidopa dulaglutide duloxetine dupilumab durlobactam durvalumab dutasteride duvelisib econazole
        eculizumab edoxaban efbemalenograstim efinaconazole eflapegrastim elbasvir eletriptan elotuzumab elranatamab elvitegravir emapalumab emicizumab
        empagliflozin emtricitabine enalapril enasidenib encorafenib enfortumab enmetazobactam enoxaparin enoxolone enrofloxacin ensartinib ensitrelvir
        entecavir entrectinib enzalutamide epcoritamab epinastine epirubicin eplerenone epolamine eptifibatide eptinezumab eravacycline erdafitinib erenumab
        ergotamine erlotinib ertapenem ertugliflozin erythromycin escitalopram esketamine esmolol esomeprazole estazolam estradiol estramustine etanercept
        ethambutol ethionamide ethosuximide ethylenediamine etidronate etidronic etonogestrel etoricoxib etravirine everolimus evinacumab evolocumab exenatide
        ezetimibe famciclovir famotidine faricimab febuxostat fedratinib felbamate felodipine fenbendazole fenfluramine fenofibrate fenoprofen fentanyl
        ferrous fexinidazole fexofenadine fidaxomicin filgrastim finafloxacin finasteride fitusiran flucloxacillin fluconazole fludrocortisone fluocinolone
        fluocinonide fluorodopa fluoroestradiol fluorometholone fluoxetine fluphenazine flurazepam flurbiprofen flutamide fluticasone fluvastatin fluvoxamine
        folic formoterol fosamprenavir foscarbidopa fosfomycin fosinopril foslevodopa fosphenytoin fostamatinib fostemsavir fremanezumab frovatriptan
        fruquintinib fumarate furazolidone furosemide fusidic futibatinib gabapentin gadodiamide galantamine galcanezumab ganaxolone ganciclovir ganirelix
        garadacimab garetosmab gatifloxacin gedatolisib gefitinib gefurulimab gemcitabine gemtuzumab gentamicin gilteritinib givosiran glargine glasdegib
        glecaprevir glibenclamide gliclazide glimepiride glofitamab glucamide glutamine glyburide glyceryl glycopyrronium golimumab goserelin govitecan
        granisetron grazoprevir guaifenesin guselkumab halcinonide haloperidol heparin hexacetonide histamine histidine histrelin hydantoin hydralazine
        hydrobromide hydrochlorothiazide hydrocodone hydrocortisone hydromorphone hydroxocobalamin hydroxychloroquine hydroxycyclophosphamide
        hydroxyethylpiperazine hyoscine hyoscyamine ibalizumab ibandronate ibandronic iberdomide ibrutinib ibuprofen icotrokinra idarubicin idarucizumab
        idelalisib ifosfamide iloperidone imatinib imipenem imipramine inavolisib inbakicept inclisiran indapamide inebilizumab infigratinib infliximab
        inotuzumab insulin iodobenzylguanidine iopromide ipilimumab ipratropium irbesartan irinotecan isatuximab isavuconazole islatravir isoniazid
        isopropanolamide isopropanolamine isosorbide isosulfan isradipine itraconazole ivabradine ivermectin ivosidenib ixekizumab kanamycin ketamine
        ketoconazole ketoprofen labetalol lacosamide lactulose lamivudine lamotrigine lanadelumab landiolol lansoprazole lapatinib larotrectinib lazertinib
        lebrikizumab lecanemab ledipasvir leflunomide lenacapavir lenalidomide leniolisib lenvatinib lercanidipine letermovir levalbuterol levamlodipine
        levetiracetam levobunolol levocarnitine levocetirizine levodopa levofloxacin levoglucose levoisomethadone levoketoconazole levoleucovorin levomefolate
        levomefolic levomenthol levomilnacipran levonordefrin levonorgestrel levorphanol levothyroxine lidocaine linagliptin lincomycin linezolid
        linvoseltamab liothyronine liraglutide lisdexamfetamine lisinopril lixisenatide lodoxamide lomustine lonafarnib loncastuximab loperamide lopinavir
        loratadine lorazepam lorlatinib losartan lovastatin loxapine luliconazole lumasiran lurasidone luspatercept macimorelin macitentan macrogol maftivimab
        marbofloxacin margetuximab maribavir marstacimab mebendazole mebeverine mecamylamine mechlorethamine medronic medroxyprogesterone mefenamic mefloquine
        meloxicam mepivacaine mepolizumab meprednisone meprobamate meropenem mesalamine metformin methamphetamine methazolamide methenamine methimazole
        methotrexate methscopolamine methsuximide methylbromide methylcobalamin methyldeoxycytidine methyldopa methylprednisolone metoclopramide metoprolol
        metronidazole micafungin miconazole midazolam milbemycin milsaperidone minocycline mirabegron mirdametinib mirikizumab mirtazapine mirvetuximab
        mitomycin mobocertinib moexipril mogamulizumab molnupiravir momelotinib mometasone monoethanolamide monoisopropanolamide mononitrate montelukast
        morphine mosunetuzumab moxetumomab moxifloxacin nadolol nafarelin nafcillin naproxen naratriptan narsoplimab natalizumab natamycin nateglinide
        naxitamab nebivolol necitumumab nedocromil nedosiran nelfinavir nemolizumab neomycin neostigmine nepafenac neratinib nevirapine niacinamide
        nicardipine nicorandil nicotinamide nifedipine nilotinib nilutamide nimesulide nimodipine nintedanib nipocalimab niraparib nirmatrelvir nirsevimab
        nisoldipine nitrofurantoin nivolumab nizatidine nonivamide noradrenaline norfloxacin norgestrel nortriptyline nusinersen nystatin obiltoxaximab
        obinutuzumab ocrelizumab octadecanamide octadecenamide octenidine odesivimab ofatumumab ofloxacin olamine olanzapine olaparib olmesartan olodaterol
        olopatadine olsalazine olutasidenib omadacycline omalizumab omaveloxolone omeprazole ondansetron ornidazole oseltamivir osimertinib oteseconazole
        oxacillin oxaliplatin oxandrolone oxazepam oxcarbazepine oxibendazole oxiconazole oxycodone oxymorphone oxytetracycline oxytocin ozenoxacin ozogamicin
        paclitaxel pacritinib palbociclib paliperidone palivizumab palonosetron palopegteriparatide pamidronate pamidronic pancuronium panitumumab
        pantoprazole paracetamol paromomycin paroxetine patisiran pazopanib pegfilgrastim pembrolizumab pemigatinib penciclovir penicillamine penpulimab
        pentobarbital pentostatin peppermint peramivir perampanel perindopril perphenazine pertuzumab pethidine pexidartinib phendimetrazine pheniramine
        phenobarbital phenoxybenzamine phenoxymethylpenicillin phentolamine phenyltoloxamine phenytoin physostigmine pibrentasvir pimecrolimus pimicotinib
        pindolol pioglitazone piperacillin piperazine pirfenidone piroxicam pirtobrutinib pitavastatin pivekimab plazomicin plecanatide plozasiran polatuzumab
        polyamide pomalidomide ponatinib posaconazole povidone pozelimab pralatrexate pralsetinib prasugrel pravastatin prazosin prednisolone prednisone
        pregabalin prezatide prilocaine primaquine primidone procainamide procaine procarbazine prochlorperazine promethazine proparacaine propionamide
        propranolol propylamine propylthiouracil propynylbutylcarbamate protamine protriptyline pyrazinamide pyridostigmine pyrilamine pyrimethamine
        pyrrolidone quazepam quetiapine quinapril quinidine quizartinib rabeprazole ractopamine raltegravir ramipril ramucirumab ranibizumab ranitidine
        ranolazine rapeseedamide rasagiline ravulizumab raxibacumab regorafenib relatlimab relebactam remdesivir remibrutinib remifentanil remimazolam
        repaglinide repotrectinib reslizumab retifanlimab revumenib rezafungin ribociclib rifampicin rifamycin rilonacept rilpivirine rilzabrutinib
        rimantadine rimegepant riociguat ripretinib risankizumab risedronate risedronic risperidone ritlecitinib ritonavir rituximab rivaroxaban rivastigmine
        rizatriptan robenacoxib rocuronium romosozumab ronidazole ropivacaine rosiglitazone rosuvastatin rozanolixizumab rucaparib rufinamide ruxolitinib
        sacituzumab sacubitril safinamide salbutamol salicylamide salmeterol samidorphan sarecycline sarilumab satralizumab saxagliptin scopolamine
        secnidazole secukinumab selegiline selpercatinib selumetinib semaglutide senna sertaconazole sertraline sevabertinib sibeprenlimab sildenafil
        silodosin siltuximab simvastatin sirolimus sitagliptin sitosterol sofosbuvir solifenacin sonidegib sonrotoclax sorafenib sotagliflozin sotalol
        sotatercept sparsentan spesolimab spironolactone stavudine streptomycin sufentanil sulbactam sulbutiamine sulconazole sulfacetamide
        sulfachlorpyridazine sulfadiazine sulfadimethoxine sulfamethoxazole sulfasalazine sulfate sulfates sulfathiazole sulopenem sulphate sumatriptan
        sunitinib sunvozertinib sutimlimab tacrolimus tadalafil tafasitamab tafenoquine talazoparib taletrectinib talquetamab tamsulosin tarlatamab tartrazine
        tazobactam tebipenem teclistamab teduglutide teicoplanin telisotuzumab telmisartan temazepam temozolomide temsavir temsirolimus teneligliptin
        tenofovir teplizumab tepotinib teprotumumab terazosin terbinafine terconazole teriflunomide teriparatide terlipressin tesamorelin tetrabenazine
        tetracaine tetracycline tezepelumab thalidomide theophylline thiamine thioridazine thonzylamine thyroxine ticagrelor ticarcillin tigecycline
        tildrakizumab tilmanocept timolol tinidazole tioconazole tiotropium tipranavir tirzepatide tislelizumab tisotumab tivozanib tizanidine tobramycin
        toceranib tocilizumab tofacitinib tolterodine tolvaptan topiramate topotecan torasemide toripalimab torsemide tovorafenib tralokinumab tramadol
        trametinib trandolapril tranexamic trastuzumab tremelimumab trenbolone treosulfan triamcinolone triazolam tricaine trichlormethiazide triclabendazole
        triethylamine trifluoperazine triisopropanolamine trilaciclib trimeprazine trimethobenzamide trimethylamine trimipramine trinitrate tripelennamine
        triptorelin trolamine tromethamine tropicamide tropolone tucatinib tulathromycin tylosin ublituximab ubrogepant umirolimus upadacitinib ustekinumab
        vaborbactam valacyclovir valbenazine valganciclovir valproate valrubicin valsartan vamorolone vancomycin vandetanib vardenafil vasopressin vecuronium
        vedolizumab velpatasvir vemurafenib venetoclax venlafaxine verapamil vericiguat vilanterol vildagliptin vilobelimab viloxazine vimseltinib vinblastine
        vismodegib voglibose vorasidenib voriconazole vortioxetine voxilaprevir vutrisiran warfarin xylazine zafirlukast zanamivir zanidatamab zanubrutinib
        zavegepant zenocutuzumab zidebactam zidesamtinib zidovudine ziftomenib zilganersen ziprasidone zolbetuximab zoledronic zolmitriptan zongertinib
        zonisamide zopiclone zuranolone
        """.split(whereSeparator: \.isWhitespace).map(String.init)

    /// Real names so close to a listed word that they would be changed into it.
    static let lookAlikes = """
        adrenalone allobarbital alphanine altacaine amphetaminil anaerococcus anastatica androsterone arginate asiatica asparto balanites bencocaine
        benzimidazole benzylpenicilloyl carbimide carbutamide carnea cephalosporium cerebelum cetostearyl chinese chloropropane chloroxine chlorproethazine
        cholesteryl chrysin cinoxacin claritin clindacin clinidine colchiceine coronaria corticool cortizone crepitans cruciata cystamine diethanolamine
        dimethylamine erythrosine ethaverine etofylline farxiga flunazine fluocortolone flutrimazole gallamine genotropin glutaminate gonorrheal heparan
        histidinal histidinate hydrocil hydroxyprogesterone hypophosphate lanatus levacetylleucine levomethadone lipocaine luteinizing madia malariae
        meclocycline medullaris meningitidis metamizole methyldopate methylhydantoin monascus monoethanolamine neral neutraphor octadecanamine omoconazole
        oxfendazole oxolamine pediarix penicilloyl percarbonate perforatum phenethylamine phenmetrazine phenylenediamine phytosterol porphyra prasterone
        prednazoline prolastin protamone prothionamide proximadiol psidium pteridium purpurea pyrrolidinone reflexa retin retinoate retinyl rhinall roxicodone
        sacubitrilat scariosus sitosteryl solfenacin sparfloxacin streptomyces subcarbonate sulfanilylurea sulfite sutent tecentriq tetrasilane throid
        tricuspidata tromantadine trophamine umbilicalis versiclear vinbarbital zostera
        """.split(whereSeparator: \.isWhitespace).map(String.init)
}
