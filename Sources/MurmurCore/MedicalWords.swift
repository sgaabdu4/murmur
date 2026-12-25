/// Medicine names come from the NHS Business Services Authority's BNF codes (November 2026) and RxNorm.
/// General words come from the SPECIALIST Lexicon (2027) and MeSH (2026), both by the U.S. National Library of Medicine, cut down to common ones in British spelling.
enum MedicalWords {
    static var general: [String] {
        """
        abdominoperineal ablation abscess absorptiometry accessorius acetabular acetabulum acetyltransferase achalasia acidaemia acidosis aciduria acinar
        Acinetobacter acromegaly acute acyltransferase adenocarcinoma adenoidectomy adenomyosis adrenal adrenocortical aeruginosa aesthetic aetiology afebrile
        agammaglobulinaemia agoraphobia alanine albumin albuminuria aldolase aldosterone alkalosis allodynia alopecia alveolar amblyopia ameloblastic
        amenorrhoea aminoglycoside aminotransferase amniocentesis ampullary amputation amylase amyloidosis anaemia anaesthesia anaesthetic analgesia analgesic
        anaphylactic anaphylaxis anaplastic anastomosis anechoic aneurysm angina angioedema angiogram angiography angiomatous angiopathy angioplasty
        ankylosing annuloplasty anorectal anorexia anosmia antenatal anterior anteroposterior antibiotic antibiotics antibodies antibody anticoagulant
        anticoagulation anticonvulsant antidepressant antiemetic antiepileptic antifungal antigen antiglobulin antihistamine antihypertensive antinuclear
        antiphospholipid antiplatelet antipsychotic antipyretic antispasmodic antiviral antral anuria anxiety aorta aortic aortocoronary aphasia apnoea
        apolipoprotein appendiceal appendicectomy appendicitis aquaporin arbuscular arcus areata areflexia arrhythmia arrhythmogenic arteria arterial
        arteriovenous arteritis arthralgia arthritis arthrocentesis arthrodesis arthrography arthropathy arthroplasty arthroscopic arthroscopy articulatio
        arylsulphatase asbestosis ascites aspartate Aspergillus asthma astigmatism astrocytoma asymptomatic ataxia atelectasis atherectomy atherosclerosis
        atlantoaxial atrial atrio atrophic atrophy aureus auscultation autism autoimmune autoinflammatory axilla azoospermia bacteraemia bacteriuria balanitis
        bancroftian baroreflex basolateral basophil benign benzodiazepine benzodiazepines bicarbonate bifemoral bigeminy biguanide bilateral biliary bilirubin
        bioartificial biopsy bipolar bisphosphate biventricular bladder blepharitis brachial bradycardia bradykinesia bradypnoea bronchial bronchiectasis
        bronchiolitis bronchitis bronchoalveolar bronchodilator bronchogram bronchopulmonary bronchoscopic bronchoscopy bronchus brucellosis buffy bulbus
        bullosa bullous bursitis cachexia caecum caeruleus caesarean calcaneal calcaneus calcification calcium Campylobacter Candida candidiasis capitatum
        capsula capsulitis carbamoyl carbamyl carbuncle carcinoma cardiogenic cardiolipin cardiology cardiomegaly cardiomyopathy cardioplegia cardiothoracic
        cardioversion cardioverter carinatum carotid carpal caspase cataract cathepsin catheter catheterisation cauda caudatus caval cavitation cellulitis
        cephalosporin cephalosporins cerebellar cerebellum cerebral cerebri cerebrospinal cerebrovascular cervical cervicitis cervix chalazion cheilitis
        chemoradiotherapy chemotherapy chiasmatic chikungunya Chlamydia chloride cholangiocarcinoma cholangiopancreatography cholangitis cholecystectomy
        cholecystitis choledochal choledocholithiasis cholelithiasis cholestasis cholestatic cholesteatoma cholesteryl chondrocalcinosis chondrodysplasia
        chorda chorea chorionic chromaffin chronic circovirus circumcision cirrhosis cisterna cisternography clathrin claudication clavicle clonus
        Clostridioides coagulopathy coccyx cochlear coeliac coeruleus coinfection colectomy colitis colonisation colonoscopy colorectal colostomy colposcopic
        colposcopy colposuspension comitant commissura comorbidities compacta complement compulsive computed congenital conjunctivitis consolidation
        constipation contagiosum contraindicated contrast cornea corneal cornu coronary cortical corticomedullary corticospinal corticosteroid corticosteroids
        cortisol costochondral costochondritis costophrenic coxsackie craniectomy craniofacial craniotomy creatine creatinine crepitations cricoarytenoid
        cricothyroid cruciate cryoelectron Cryptococcus cryptorchidism culture cyanosis cystadenoma cystatin cystica cystitis cystoscopy cystostomy cytology
        cytomegalovirus cytometry cytopenia debridement decidua deferens defibrillator deficiency degenerative dehydrogenase delirium dementia demyelinating
        demyelination dengue densitometry dentata dentatus depressive dermatitis dermatology desmoplastic dextro diabetes dialysis diaphyseal diarrhoea
        diarrhoeal diastolic differential difficile dioxygenase diphosphatase diphtheria diplopia discectomy dislocation dismutase dispar dissection distal
        diuretic diverticulitis diverticulosis dodecyl dorsomedial duodenal duodenitis duodenostomy duodenum dysarthria dyskinesia dyslexia dyslipidaemia
        dysmenorrhoea dyspareunia dyspepsia dysphagia dysphasia dysphonia dysplasia dysplastic dyspnoea dysregulation dyssynergia dystonia dysuria ecchymosis
        echocardiogram echocardiography echogenic eclampsia ectasia ectopia ectopic eczema effusion ejection elastica elastography electrocardiogram
        electroencephalogram electrogram electrolyte electrolytes electromyography electrophoresis electrospray embolisation embolism eminentia emphysema
        empyema encephalitis encephalopathy endarterectomy endocardial endocarditis endocrinology endolymphatic endometrial endometrioid endometriosis
        endometrium endoscopic endoscopy endothelioma endovascular enhancement enterochromaffin Enterococcus enterostomy entorhinal eosinophil eosinophilia
        epicardial epicondylitis epidemiologic epididymitis epigastric epiglottitis epilepsy epileptiform epimerase episiotomy epistaxis epithelioid
        epithelioma equina eructation erythema erythematosus erythematous erythro erythrocyte erythroderma erythroleukaemia erythropoietin Escherichia ethmoid
        exacerbation excision exertional exome externa extracranial extrahepatic extraocular faecal fasciculation fasciculus fasciitis febrile femoral femoro
        femur ferritin fertilisation fibre fibrillation fibrinogen fibroadenoma fibroid fibromyalgia fibrosis fibula fibular filtration fimbria fissure
        fistula fixation flowmetry fluoroquinolone flutter foetal foetus follicle folliculitis foraminotomy fraction fracture frontal fundoplication
        fundoscopy fundus furuncle gadolinium galactorrhoea galactosaemia gastrectomy gastric gastritis gastrocnemius gastroenteritis gastroenterology
        gastroepiploic gastrointestinal gastroplasty gastroscopy gastrostomy gestational gingivitis glaucoma glioblastoma glioma globus glomerular
        glomerulonephritis glomerulopathy glomus glossitis glucan glucosidase glucosyl glucuronidase gluteal glycosuria glycosylation goitre gonadotropin
        gonorrhoea granulomatosis granulosa gravidarum gravis gynaecologic gynaecological gynaecology gynaecomastia habenular haemagglutination
        haemangioendothelioma haemangioma haematemesis haematochezia haematocrit haematologic haematological haematology haematoma haematopoietic
        haematoporphyrin haematuria haemochromatosis haemodialysis haemodynamic haemofiltration haemoglobin haemoglobinuria haemogram haemolytic
        haemophagocytic haemophilia Haemophilus haemoptysis haemorrhage haemorrhagic haemorrhagica haemorrhoid haemorrhoidectomy haemorrhoids haemostatic
        haemothorax halitosis hallucinations hamartoma hamstring Helicobacter hemicolectomy hemiparesis hemiplegia hemithorax heparan hepatectomy hepatic
        hepatitis hepato hepatobiliary hepatocellular hepatomegaly hepatorenal hepatosplenomegaly hereditary hernia herpes heterochromic heterogeneous
        heteronuclear heterotopic hidradenitis hilar hippocampal hirsutism histiocytic histopathology homogeneous horsesickness hospitalisation humeral
        humerus hybridisation hydrocele hydrocephalus hydronephrosis hydroxylase hyperactivity hyperaemia hyperalgesia hyperbilirubinaemia hypercalcaemia
        hypercapnia hypercapnic hypercholesterolaemia hyperdense hyperechoic hyperemesis hyperglycaemia hyperglycaemic hyperhidrosis hyperimmunoglobulin
        hyperintense hyperkalaemia hyperkeratosis hyperlipidaemia hyperlipoproteinaemia hypermetropia hypermobility hypernatraemia hyperosmolar
        hyperparathyroidism hyperpigmentation hyperplasia hyperplastic hyperprolactinaemia hyperreflexia hypersensitivity hypertension hyperthyroidism
        hypertonia hypertriglyceridaemia hypertrophic hypertrophy hyperuricaemia hypocalcaemia hypodense hypoechoic hypogammaglobulinaemia hypoglossal
        hypoglycaemia hypogonadism hypointense hypokalaemia hypomagnesaemia hyponatraemia hypoparathyroidism hypophosphataemia hypophosphataemic hypophysial
        hypopituitarism hypoplasia hypoplastic hypotension hypothalamus hypothyroidism hypotonia hypoxaemia hypoxia hysterectomy hysterosalpingography
        hysteroscopy iatrogenic ichthyosis ictal idiopathic ileal ileocaecal ileostomy ileum ileus iliac immobilisation immunisation immunoblastic immunoblot
        immunoglobulin immunoprecipitation immunosuppressant immunosuppressive immunotherapy impetigo incontinence infarct infarction infection infertility
        infiltrate infiltrates inflammation inflammatory influenzae infraclavicular infraspinatus inguinal inotrope insomnia insulinoma interatrial
        intermedius intermittent interna interphalangeal interpositus interstitial intertrigo intima intolerance intraabdominal intraarterial intracardiac
        intracerebral intracranial intradermal intraductal intragastric intrahepatic intramuscular intraocular intraoperative intraperitoneal intrathecal
        intrathoracic intrauterine intravenous intraventricular intravesical intravitreal intubation intussusception ionisation iridotomy iritis ischaemia
        ischaemic isoechoic isthmic jaundice jejunal jejunostomy jejunum jugular keratitis keratoacanthoma keratoderma keratoplasty keratosis kernicterus
        ketoacid ketoacidosis ketoglutarate ketonuria kinase Klebsiella kyphoplasty kyphosis labyrinthitis lamin laminectomy laminotomy laparoscopic
        laparoscopy laparotomy laryngeal laryngectomy laryngitis lateral laxative Legionella leiomyoma lemniscus leptospirosis lesion lethargy leucocyte
        leucocytosis leucodystrophy leucoencephalopathy leucopenia leucorrhoea leukaemia leukaemic leukomalacia levator lichen lichenification lichenoid
        ligament ligamentum limbal limitans lipase lipoprotein liposomal lissencephaly lithotomy lithotripsy livedo lobectomy lobulated lobus localisation
        locoregional longissimus lordosis lucency lumbar lumbosacral lumpectomy lupus luteinising luxatio lymphadenectomy lymphadenitis lymphadenopathy
        lymphangitis lymphatic lymphocyte lymphocytosis lymphoma lymphopenia lymphoproliferative lymphosarcoma lymphotropic macrolide macular maculopapular
        maculopathy magnesium magnetic magnetisation magnocellular magnus malaise malar malaria maligna malignancy malignant malleolus mammogram mammographic
        mandibular mannosidase masseteric mastectomy mastitis mastoid mastoidectomy maxillary measles media medial mediastinal mediastinum medullary megacolon
        melaena melanocytic melanoma melasma mellitus membrana membrane meningioma meningitis meniscal meniscus menopause menorrhagia merozoite mesangial
        mesenteric mesentery mesial mesocolon mesothelioma metacarpal metaphyseal metaplasia metastases metastasis metastatic metatarsal metrorrhagia
        microalbuminuria microcalcification microelectrode microparticle microsatellite microspora microvessel migraine miliaria miliary miscarriage mitral
        mobilisation molluscum monocyte monocytic morphea mucinous mucocutaneous multicystic multidetector multidisciplinary multidrug multiforme multilocular
        multilocus multiple multipotent multislice mumps musculus myalgia myasthenia myasthenic Mycoplasma myelocytic myelodysplastic myelogenous myeloma
        myelopathy myeloproliferative myoblast myocardial myocarditis myocardium myocyte myomectomy myometrium myopia myositis myotomy myxoedema myxoid naevus
        narcolepsy nasopharyngeal nebuliser necrosis necrotic necrotising Neisseria neoadjuvant neoformans neonatal neoplasm neoplastic neovascular
        neovascularisation nephrectomy nephritis nephrocalcinosis nephrogenic nephrolithiasis nephrology nephropathy nephrosclerosis nephrostomy nephrotic
        nervus neuralgia neurite neuro neurocognitive neurodevelopmental neuroectodermal neurofilament neurology neuron neuropathic neuropathy neurosecretory
        neurovascular neutralisation neutropenia neutrophil neutrophils nigra nigricans nocturia nodosa nodular nonketotic nonsmall noradrenergic normoblast
        norovirus nystagmus obesity obsessive obstetrics obstruction obstructive occipital occlusion occlusive oculocutaneous oculofacial odontogenic
        odynophagia oedema oedematous oesophageal oesophagectomy oesophagitis oesophagogastroduodenoscopy oesophagus oestradiol oestrogen oestrus
        oligohydramnios oligomenorrhoea oligospermia oliguria omental omentum oncology onychodysplasia onychomycosis oophorectomy opacification opacity
        ophthalmology ophthalmopathy opioid optic orchitis organisation organisational orofaciodigital oropharyngeal orthopaedics orthopnoea osteoarthritis
        osteoarthropathy osteodystrophy osteomyelitis osteopenia osteophyte osteoporosis osteosynthesis osteotomy ostium otalgia otitis otoacoustic
        otolaryngology otorrhoea ovarian oxido oxidoreductase pacemaker paediatric paediatrics pallidal pallidum palmoplantar palpation palpitations
        pancreatic pancreatitis pancytopenia pansystolic papilloedema papule papulosa parabrachial paracentesis paraesthesia paralysis paraneoplastic
        paraplegia parathyroid parathyroidectomy parenchyma parenchymal paresis paresthesiae parietal parkinsonian parkinsonism parotid partum patella
        patellar patellofemoral patency pathology pathophysiology pedunculata pedunculus pemphigoid pemphigus penicillin percussion percutaneous perforation
        periapical periaqueductal pericardial pericarditis pericardium perihilar perinatal perineal perineum periodontitis perioperative peritoneal
        peritonitis periumbilical periventricular persistent pertussis petechiae phacoemulsification phalangeal phalanx pharyngeal pharyngitis phenylketonuria
        phimosis phlebitis phonophobia phosphatase phosphate phosphatidylinositol phosphoribosyl phosphoribosyltransferase photophobia physiotherapy
        pigmentosum pilus pituitary pityriasis placenta plantar planum planus plasmacytoid plasmapheresis platelets plegia pleural pleurisy plica
        pneumonectomy pneumonia pneumoniae pneumonitis pneumothorax polarisation polyangiitis polyarteritis polycystic polycythaemia polyendocrinopathy
        polyglandular polyhydramnios polymyalgia polyomavirus polyp polypectomy polyuria ponto popliteal porphyria portal portosystemic posterior
        posteroanterior posterolateral postnatal postoperative postpartum postprandial posttraumatic potassium praevia precentral preeclampsia preganglionic
        pregnancy preoperative preoptic pressurised presyncope pretectal previa procalcitonin proctitis profunda profundus progesterone prognosis progressive
        prolactin promyelocytic prophylaxis propionyl propria prostate prostatectomy prostatic prostatitis proteinuria prothrombin provisional proximal
        pruritus Pseudomonas pseudoobstruction pseudotumour psoas psoriasis psychosis pterygium pterygoid ptosis pulpal pulvinar purpura pustule
        pyelonephritis pylori pyloric pyometra pyrexia pyruvic pyuria quadriceps quadriplegia radial radiculopathy radiograph radiotherapy radius
        randomisation raphe rectal rectosigmoid recurrent refractory regio regurgitation relapse remission renal reperfusion resistant resonance reticulocyte
        reticulonodular retina retinal retinopathy retrograde retroperitoneal retrosternal reuptake revascularisation rhabdomyolysis rheumatica rheumatoid
        rheumatology rhinitis rhinosinusitis rhizotomy rhonchi ribonucleoprotein rigidity rigor rigors rolandic rosacea rotator rotavirus rubella ruber rubral
        sacral sacrococcygeal sacroiliac Salmonella salpingectomy salpingitis saphenous sarcoidosis sarcoma scabies scapula schistosomiasis schizophrenia
        sciatica scintigraphy scleroderma sclerosing sclerosis sclerotherapy scoliosis scotoma sedation sedative seizure semialdehyde semimembranosus
        semitendinosus sensitisation sensitivity sepsis septal septate septation septicaemia septoplasty serogroup serology serratus Shigella sialadenitis
        sialic sicca sideroblastic sigmoidoscopy silicosis sinusitis skinfold sleepiness sodium soleus somatoform somnolence spasticity sphenoid
        sphincterotomy sphingomyelinase spiculated spino spinocerebellar spirometry splenectomy splenic splenomegaly spondylitis spondylolisthesis spondylosis
        stabilisation staghorn Staphylococcus statin steatosis stenosis stenotic stent sterilisation sternocostal sternotomy sternum stomatitis strabismus
        Streptococcus striatal stridor stroke stroma stromal struma subacromial subaortic subarachnoid subclavian subcutaneous subdural subepithelial
        sublingual subluxation submandibular submucous subnucleus subscapularis substantia substernal subthalamic succinic sulfonylurea sulphatase
        supplementation suppurativa supraclavicular suprapubic supraspinatus supraventricular sylvian sympatho symptomatic synaptosome synchronisation syncope
        synovitis synthetase syphilis syringomyelia systolic tachyarrhythmia tachycardia tachypnoea tamponade tarda tarsal tectum tegmental tegmentum
        telencephalic temporal temporomandibular tenderness tendinitis tendinopathy tendon teres testicular testosterone tetanus thalamus thalassaemia
        thermogravimetry thoracentesis thoracic thoracoabdominal thoracoscopic thoracotomy thrombectomy thrombin thrombocytopenia thrombocytopenic
        thrombocytosis thrombolysed thrombolysis thrombolytic thrombophlebitis thromboplastin thrombosis thymic thyroid thyroidectomy thyroiditis thyroplasty
        thyrotoxicosis thyrotropin tibia tibial tibiofibular tinea tinnitus titer tolerant tomography tonometry tonsillectomy tonsillitis toxoid toxoplasmosis
        trabeculectomy trachea tracheal tracheostomy transabdominal transaminase transcarbamylase transcatheter transcranial transcutaneous transferase
        transferrin transhepatic transluminal transoesophageal transthoracic transurethral transvaginal transversus tremor treponemal tricuspid trigeminal
        triglycerides trigonum triiodothyronine trochanter trochanteric troponin truncal tubectomy tuberculosis tuberculum tubulin tubulointerstitial
        tularaemia tumour tumoural tunnel tympanic tympanoplasty typhi typhoid tyrosinaemia ulcer ulnar ultrasonography ultrasound umbilical unilateral
        uniparental uraemia uraemic ureter ureteric ureteroscopy ureterostomy urethra urethral urethritis urolithiasis urology uroporphyrinogen urticaria
        uterine utilisation uveitis vaginal vaginitis vaginosis valgus valvotomy valvuloplasty varicella varices varicocele varicocelectomy varicose variola
        varix varus vascular vasculitis vasculopathy vasectomy vasodilator vasopressor vastus venosus venous ventilation ventricular ventriculoperitoneal
        venule verrucous versicolor vertebra vertebral vertebrobasilar vertebroplasty vertigo vesical vesicle vestibular virion vitamin vitelliform vitelline
        vitiligo vitrectomy vitreous vivax volar volvulus vulval vulvovaginal vulvovaginitis wheeze xerosis xerostomia xiphoid zonula zoster zygomatic
        """.split(whereSeparator: \.isWhitespace).map(String.init)
    }

    static var drugs: [String] {
        """
        abacavir abaloparatide abatacept abciximab abemaciclib Abilify abiraterone abrocitinib acalabrutinib acamprosate acarbose acebutolol aceclofenac
        aceglutamide acemetacin acenocoumarol aceponate acepromazine acetarsol acetazolamide acetohydroxamic acetoin acetonide acetylcysteine aciclovir
        acidandnutritional acipimox acitretin aclidinium acoramidis acrivastine acyclovir adalimumab adapalene addaven adefovir ademetionine adjuvanted
        adrenaline aducanumab afatinib aflibercept agalsidase agomelatine alafenamide alanyl alanylglutamine albendazole albiglutide albuterol alcaftadine
        alclometasone aldesleukin alectinib alemtuzumab alendronate alendronic alexitol alfacalcidol alfentanil alfuzosin alginate alimemazine alirocumab
        aliskiren alitretinoin allantoin Allegra allopurinol almotriptan alogliptin alosetron alpelisib alprazolam alprostadil alteplase alverine alzheimers
        amantadine ambrisentan ambroxol amcinonide amdinocillin amifostine amikacin amilofruse amiloride amilozide aminoglutethimide aminolevulinate
        aminopentamide aminophylline aminopromazine aminopropazine aminosalicylic amiodarone amisulpride amitriptyline amivantamab amlodipine amobarbital
        amorolfine amoxapine amoxicillin amoxiclav amphetamine amphoteracin amphotericin ampicillin amprenavir amsacrine amylmetacresol anagrelide anakinra
        androstanalone anidulafungin anifrolumab ansuvimab antazoline antileprotic antirheumatic antithymocyte apalutamide apitegromab apixaban apomorphine
        apraclonidine apremilast aprepitant aprocitentan aprotinin arachis arformoterol arginate argipressin Aricept aripiprazole artemether artenimol
        articaine asciminib asenapine asfotase asparaginase aspart aspirin Asthalin atacicept atazanavir atenolol atezolizumab Ativan atogepant atoltivimab
        atomoxetine atorvastatin atosiban atovaquone atracurium atrasentan Atrovent Augmentin auranofin aurothiomalate Avamys avanafil avapritinib avelumab
        avibactam aviptadil avutometinib axatilimab axitinib azacitidine azapropazone azatadine azelaic azelastine azilsartan Azithral azithromycin aztreonam
        baclofen Bactrim baloxavir balsalazide bambuterol baricitinib basiliximab bazedoxifene becaplermin beclometasone beclometdiprop beclomethasone
        Becosules bedaquiline belantamab belatacept belimumab belumosudil bemiparin bempedoic benazepril bendamustine bendroflumethiazide beneldopa benorilate
        benperidol benphothiamine benralizumab benserazide benzalkonium benzatropine benzbromarone benzgalantamine benzhydrocodone benznidazole benzocaine
        benzphetamine benzydamine benzylpenicillin bepotastine besifloxacin besilate Betadine betahistine betamethasone betaxolol bethanechol Betnovate
        bevacizumab bexagliflozin bexarotene bezafibrate bezlotoxumab bicalutamide bictegravir bifonazole bilastine bimatoprost bimekizumab binimetinib
        biperiden bisabolol bisacodyl bisoprolol bisphosphonate bisulfate bleomycin blinatumomab boceprevir bortezomib bosentan bosutinib brensocatib
        brentuximab brepocitinib bretylium brexanolone brexpiprazole brigatinib Brilinta brimonidine brincidofovir brinzolamide brivaracetam brodalumab
        brolucizumab bromazepam bromfenac bromhexine bromide bromocriptine brompheniramine Budecort budesonide bumetanide bupivacaine buprenorph buprenorphine
        burosumab Buscopan buserelin buspirone busulfan butobarbital butoconazole butylbromide butylscopolamine cabazitaxel cabergoline cabotegravir
        cabozantinib calamine calcifediol calcipotriol calcitriol caldiamide calmette Calpol camsilate canagliflozin canakinumab candesartan Canesten
        cangrelor cannabidiol canrenoate capecitabine caplacizumab capmatinib capreomycin captopril carbachol carbamate carbamazepine carbamide carbenoxolone
        carbetocin carbidopa carbimazole carbinoxamine carbocisteine carbohyd carbomer carboplatin carboprost carboxamide carboxymaltose careldopa carglumic
        cariprazine carmellose carmustine carnitine carprofen carteolol carvedilol caspofungin catumaxomab cefaclor cefadroxil cefalexin cefamandole cefazolin
        cefdinir cefepime cefiderocol cefixime cefoperazone cefotaxime cefotetan cefoxitin cefpirome cefpodoxime cefprozil cefradine ceftaroline ceftazidime
        ceftiofur ceftobiprole ceftolozane ceftriaxone cefuroxime celecoxib celiprolol Cellcept cemdisiran cemiplimab cenobamate ceramide ceritinib
        cerivastatin certolizumab certoparin cetirizine cetomacrogol cetrimide cetrorelix cetuximab cetylpyridinium chenodeoxycholic chlohexidine chlorhex
        chlorhexidine chlormethine chloroprocaine chloroquine chlorothiazide chloroxylenol chlorphenamine chlorpheniramine chlorpromazine chlorpropamide
        chlorprothixene chlortalidone chlorthalidone cholamide cholecalciferol cholesterol cholestyramine cholic choriogonadotropin Cialis ciclesonide
        ciclosporin cidofovir cilastatin cilazapril cilexetil cilnidipine cilostazol cimetidine cinacalcet cinchocaine cinnarizine Cipralex ciprofibrate
        ciprofloxacin ciprofloxain Ciproxin cisapride cisatracurium cisplatin citalopram cladribine clarithromycin Clarityn clascoterone Clavam clavulanic
        clemastine clesrovimab clevidipine Clexane climbazole clindamycin clioquinol clobazam clobetasol clobetasone clocortolone clodronate clofarabine
        clofazimine clomethiazole clomifene clomipramine clonazepam clonidine clopidogrel cloral clorazepate clotiapine clotrimazole clozapine Clozaril
        co-amoxiclav co-beneldopa co-careldopa co-codamol co-dydramol co-trimoxazole cobamamide cobicistat cobimetinib cocois codamol codaprin codeine
        colchicine colecalciferol colestilan colestipol colestyramine colistimeth colistimethate colistin Combiflam concizumab conivaptan copanlisib
        corifollitropin cortisone cosibelimab Crestor crisantaspase crizanlizumab crizotinib Crocin cromoglicate crospovidone crotamiton crovalimab
        cyanocobalamin cyclizine cyclopenthiazide cyclopentolate cyclophosphamide cyclosilicate cyprindiol cyproheptadine cyprote cyproterone cysteamine
        cytarabine cytisinicline dabigatran dabrafenib dacarbazine daclatasvir daclizumab dacomitinib dactinomycin Daktacort dalbavancin dalfopristin
        dalteparin danaparoid danazol danthramer danthrusate dantrolene dantron dapagliflozin dapiprazole dapoxetine dapsone daptomycin daratumumab
        darbepoetin daridorexant darifenacin darolutamide darunavir dasabuvir dasatinib datopotamab daunorubicin debrisoquine decanoate decitabine decylamine
        defactinib deferasirox deferiprone deferoxamine deflazacort degarelix degludec dehydrocholesterol delafloxacin delamanid delgocitinib demeclocycline
        denosumab depemokimab dequalinium deracoxib dergocrine Dermovate deruxtecan desferrioxamine desipramine desloratadine deslorelin desloughing
        desmopressin desogestrel desonide desoximetasone detemir deucravacitinib deuruxolitinib deutetrabenazine dexameth dexamethasone dexamfetamine
        dexbrompheniramine dexchlorpheniramine dexibuprofen dexketoprofen dexlansoprazole dexmethylphenidate dexpanthenol dexrazoxane dextroamphetamine
        dextromethorphan dextromoramide dextropropoxyphene diacetate diamorphine diazepam diazoxide dibrompropamidine dibucaine dichlorobenzyl
        dichlorphenamide dicitratobismuthate diclofenac dicloxacillin dicycloverine dienogest diethanolamide diethylamine diethylcarbamazine
        diethylenetriamine diflorasone Diflucan diflucortolone diflunisal Digene digoxin dihydrate dihydrochloride dihydrocloride dihydrocodeine
        dihydroergotamine dihydrogen dihydrotachysterol diisopropanolamide diisopropanolamine diisopropylamine diketopiperazine diloxanide diltiazem
        dimenhydrinate dimesylate dimethylacetamide dimethylaminopropylamine dimethylhydantoin dimeticone dinitrate dinoprostone dinutuximab diosmin
        diphenhydramine diphenox dipipanone dipivefrine dipivoxil dipotassium dipropionate diptheria disodium disoproxil disopyramide distigmine disulfiram
        ditetracycline dithranol dobutamine docetaxel docusate dolasetron dolutegravir domperidone donanemab donepezil dopamine dopexamine doravirine
        doripenem dornase dorzolamide dostarlimab dosulepin doxapram doxazosin doxepin doxofylline doxorubicin doxycycline doxylamine dronabinol dronedarone
        droperidol drospirenone drotrecogin droxidopa dulaglutide Dulcolax duloxetine dupilumab durlobactam durvalumab dutasteride duvelisib dydramol
        dydrogesterone econazole Ecosprin eculizumab edisilate edoxaban edrophonium efalizumab efavirenz efbemalenograstim efinaconazole eflapegrastim
        eflornithine elafibranor elbasvir eletriptan eliglustat elinzanetant Eliquis elosulfase elotuzumab elranatamab eltrombopag Eltroxin eluxadoline
        elvitegravir emapalumab embonate emedastine emicizumab empagliflozin emtricitabine enalapril enantate enasidenib Enbrel encorafenib enfortumab
        enfuvirtide enmetazobactam enoxaparin enoximone enoxolone enrofloxacin ensartinib ensitrelvir entacapone entecavir entrectinib Entresto enzalutamide
        epcoritamab Epilim epinastine epirubicin eplerenone epoetin epolamine epoprostenol eprosartan eptifibatide eptinezumab eravacycline erbumine
        erdafitinib erdosteine erenumab ergotamine eribulin erlotinib ertapenem ertugliflozin erythromycin escitalopram esketamine eslicarbazepine esmolol
        esomeprazole estazolam estetrol estradiol estramustine estrone estropipate etabonate etamsylate etanercept etexilate ethambutol ethanolamine
        ethinylestradiol ethionamide ethosuximide ethylenediamine ethylsuccinate etidronate etidronic etilefrine etodolac etomidate etonogestrel etoposide
        etoricoxib etravirine etynodiol Eumovate everolimus evinacumab evolocumab exemestane exenatide expectorantand ezetimibe famciclovir famotidine
        fampridine faricimab febuxostat fedratinib felbamate felbinac felodipine fenbendazole fenbufen fenfluramine fenofibrate fenoprofen fenoterol fentanyl
        fenticonazole feredetate Ferinject ferrous ferumoxytol fesoterodine fexinidazole fexofenadine fezolinetant fidaxomicin filgotinib filgrastim
        finafloxacin finasteride finerenone fingolimod fitusiran Flagyl flavoxate flecainide Flixotide fluampicil flubiprofen flucloxacillin fluconazole
        fludarabine fludrocortisone fludroxycortide flumactone flumazenil flumetasone flunarizine flunisolide flunitrazepam fluocinolone fluocinonide
        fluocortolone fluorodopa fluoroestradiol fluorometholone fluorouracil fluoxetine flupentixol fluphenazine fluprednidene flurazepam flurbiprofen
        flutamide fluticasone flutrimazole fluvastatin fluvoxamine folic folinate follitropin fondaparinux Foracort formoterol Forxiga Fosamax fosamprenavir
        fosaprepitant foscarbidopa foscarnet fosfestrol fosfomycin fosinopril foslevodopa fosphenytoin fostamatinib fostemsavir framycetin fremanezumab
        frovatriptan fruquintinib fulvestrant fumar fumarate fumaric furazolidone furosemide fusafungine fusidate fusidic futibatinib gabapentin gadodiamide
        galantamine galcanezumab galsulfase Galvus gamolenic ganaxolone ganciclovir ganirelix garadacimab garetosmab gatifloxacin Gaviscon gedatolisib
        gefapixant gefitinib gefurulimab gelatin Gelusil gemcitabine gemeprost gemfibrozil gemtuzumab gentamicin gestonorone gestrinone gilteritinib gimeracil
        givosiran glargine glasdegib glatiramer glecaprevir glibenclamide gliclazide glimepiride gliquidone glofitamab glucamide gluconate Glucophage
        glulisine glutamine glutaraldehyde glyburide glycerophosphate glyceryl Glycomet glycopyrronium golimumab gonadorelin goserelin govitecan granisetron
        grazoprevir guaifenesin guanethidine guanfacine guerin guselkumab gutamine haemorrhoidal halcinonide haloperidol halquinol hamamalis hemisulphate
        heparin heparinoid hesperidin hexacetonide hexanoate hexetidine hexylresorcinol hippurate histamine histidine histrelin homatropine Humalog Humira
        humpapvirus hyaluronidase hydantoin hydralazine hydrobrom hydrobromide hydrochlorothiazide hydrocodone hydrocort hydrocortisone hydroflumethiazide
        hydromorphone hydrotalcite hydroxocobalamin hydroxycarbamide hydroxychloroquine hydroxycyclophosphamide hydroxyethylpiperazine hydroxyprogesterone
        hydroxyquinoline hyetellose hyoscine hyoscyamine hypromellose ibalizumab ibandronate ibandronic iberdomide ibrutinib ibuprofen icatibant ichthammol
        icosapent icotrokinra idarubicin idarucizumab idelalisib idoxuridine ifosfamide iloperidone iloprost imatinib imidapril imiglucerase imipenem
        imipramine imiquimod immunomodulating Imodium Imuran inavolisib inbakicept inclisiran indacaterol indapamide indinavir indometacin indoramin
        inebilizumab infigratinib infliximab ingenol inotuzumab insulin iodobenzylguanidine iopromide ipilimumab ipratropium irbesartan irinotecan isatuximab
        isavuconazole isetionate islatravir isocarboxazid isometheptene isoniazid isonicotinate isophane isopropanolamide isopropanolamine isosorbide
        isosulfan isotretinoin ispaghula isradipine itraconazole ivabradine ivacaftor ivermectin ivosidenib ixazomib ixekizumab Januvia japanese Jardiance
        kanamycin Keppra ketamine ketanserin ketoconazole ketoprofen ketorolac ketotifen Klaricid labetalol lacidipine lacosamide lactitol lactobionate
        lactulose Lamictal Lamisil lamivudine lamotrigine lanadelumab landiolol lanreotide lansoprazole Lantus lapatinib laronidase laropiprant larotrectinib
        lazertinib lebrikizumab lecanemab ledipasvir leflunomide lenacapavir lenalidomide leniolisib lenograstim lenvatinib lepirudin lercanidipine letermovir
        letrozole leuprorelin levalbuterol levamlodipine Levemir levetiracetam levobunolol levobupivacaine levocabastine levocarnitine levocetirizine levodopa
        levofloxacin levofolinate levofolinic levoglucose levoisomethadone levoketoconazole levoleucovorin levomefolate levomefolic levomenthol
        levomepromazine levomilnacipran levonordefrin levonorgestrel levorphanol levothyroxine Lexapro lidocaine linaclotide linagliptin lincomycin linezolid
        linvoseltamab linzagolix liothyronine lipegfilgrastim Lipitor liraglutide lisdexamfetamine lisinopril lispro lisuride lixisenatide lodoxamide
        lofepramine lofexidine lomitapide lomustine lonafarnib loncastuximab loperamide lopinavir loprazolam loratadine lorazepam lorlatinib lormetazepam
        lornoxicam losartan loteprednol lovastatin loxapine lubiprostone luliconazole lumacaftor lumasiran lumefantrine lumiracoxib lurasidone luspatercept
        lusutrombop lutropin lymecycline Lyrica macimorelin macitentan Macrobid macrogol Madopar mafenide maftivimab magaldrox maltol mandelic maprotiline
        maraviroc marbofloxacin marboxil margetuximab maribavir marstacimab mazindol mebendazole mebeverine mebutate mecamylamine mecasermin mechlorethamine
        meclozine mecobalamin mecysteine medoxomil medronic medroxyprogesterone mefenamic mefloquine Meftal megestrol meglumine meloxicam melperone melphalan
        memantine menadiol menotrophin mepenzolate mepivacaine mepolizumab meprednisone meprobamate meptazinol mepyramine mercaptamine mercaptopurine
        meropenem mesalamine mesilate mesna mesterolone mestranol mesuximide mesylate metabol metaraminol metasulphobenzoate metformin methamphetamine
        methazolamide methenamine methiamol methimazole methotrexate methoxamine methoxsalen methoxy methoxyflurane methscopolamine methsuximide methylbromide
        methylcellulose methylcobalamin methyldeoxycytidine methyldopa methylnaltrexone methylprednisolone methyltestosterone methysergide metilsulfate
        metipranolol metoclopramide metolazone metoprolol metreleptin metronidazole metyrapone mexiletine mianserin micafungin miconazole midazolam midodrine
        midostaurin migalastat miglustat milbemycin milrinone milsaperidone minocycline mirabegron mirdametinib mirikizumab mirtazapine mirvetuximab
        misoprostol mitomycin mitotane mitoxantrone mivacurium mizolastine mobocertinib moclobemide modafinil moexipril mofetil mogamulizumab molgramostim
        molnupiravir momelotinib mometasone monobasic monoethanolamide monoisopropanolamide mononitrate monosulfate Montair montana montelukast morphine
        mosunetuzumab Mounjaro Movicol moxetumomab moxifloxacin moxisylyte moxonidine mucate mycophenolate mycophenolic nabilone nabumetone nadolol nafarelin
        nafcillin naftidrofuryl nalbuphine naldemedine nalidixic nalmefene naloxegol naphazoline naproxen naratriptan narsoplimab Nasonex natalizumab
        natamycin nateglinide naxitamab nebivolol necitumumab nedocromil nedosiran nefazodone nefopam nelarabine nelfinavir nemolizumab neomycin Neoral
        neostigmine nepafenac neratinib netarsudil netilmicin netupitant Neurobion neuromuscularar nevirapine Nexium niacinamide nicardipine nicorandil
        nicotinamide nicotinates nifedipine nifurtimox nilotinib nilutamide nimesulide nimodipine nintedanib nipocalimab niraparib nirmatrelvir nirsevimab
        nisoldipine nitazoxanide nitisinone nitrofurantoin nivolumab nizatidine nomegestrol nonivamide nonoxinol noradrenaline norethisterone norfloxacin
        norgestrel nortriptyline Novorapid noxytiolin Nurofen nusinersen nystatin obeticholic obiltoxaximab obinutuzumab ocrelizumab octadecanamide
        octadecenamide octenidine octreotide odesivimab ofatumumab ofloxacin olamine olanzapine olaparib olmesartan olodaterol olopatadine olsalazine
        olutasidenib omadacycline omalizumab omaveloxolone ombitasvir omeprazole ondansetron opicapone orciprenaline orforglipron orlistat ornidazole orotate
        orphenadrine oseltamivir osimertinib ospemifene oteracil oteseconazole oxacillin oxaliplatin oxandrolone oxazepam oxcarbazepine oxetacaine
        oxibendazole oxiconazole oxitriptan oxitropium oxprenolol oxybate oxybuprocaine oxybutynin oxycodone oxyhydroxide oxymetazoline oxymetholone
        oxymorphone oxypertine oxytetracycline oxytocin ozanimod Ozempic ozenoxacin ozogamicin paclitaxel pacritinib padimate palbociclib palifermin
        paliperidone palivizumab palonosetron palopegteriparatide pamidronate pamidronic pancuronium panitumumab panobinostat Pantocid pantoprazole
        papaveretum papillomavirus paracetamol parasiticidal parecoxib paricalcitol paritaprevir paromomycin paroxetine pasireotide patiromer patisiran
        pazopanib pegaptanib pegaspargase pegfilgrastim pegol pegvisomant pembrolizumab pemetrexed pemigatinib penciclovir penicillamine penpulimab
        pentahydrate pentobarbital pentosan pentostatin pentoxifylline peppermint peramivir perampanel pergolide pericyazine perindopril perphenazine
        pertuzumab pethidine pexidartinib phenazone phendimetrazine phenindione pheniramine phenobarbital phenothrin phenotrope phenoxybenzamine
        phenoxyethanol phenoxymethylpenicillin phenprocoumon phentolamine phenylbutyrate phenylprop phenylpropanolamine phenyltoloxamine phenytoin pholcodine
        physostigmine phytomenadione pibrentasvir picosulfate pimecrolimus pimicotinib pimozide pindolol pioglitazone piperacillin piperaquine piperazine
        pipobroman pipotiazine piracetam pirenzepine pirfenidone Piriton piroxicam pirtobrutinib pitavastatin pitolisant pivalate pivekimab pivmecillinam
        pizotifen Plaquenil Plavix plazomicin plecanatide plerixafor plozasiran podophyllotoxin podophyllum polatuzumab policosanol polihexanide poloxamer
        polyamide polynoxylin polysulfate polythiazide pomalidomide ponatinib porfimer posaconazole povidone pozelimab pralatrexate pralsetinib pramipexole
        pranobex prasterone prasugrel pravastatin prazosin prednisolone prednisone pregabalin prenozide prepartions prezatide pridinol prilocaine primaquine
        primidone pristinamycin procainamide procaine procarbazine prochlorperazine procyclidine proflavine Prograf proguanil Prolia promazine promethazine
        propafenone propamidine propantheline proparacaine propionamide propiverine propranolol propylamine propylthiouracil propynylbutylcarbamate protamine
        protirelin protriptyline proxamol proxymetacaine Prozac prucalopride Pulmicort pulmon pyrazinamide pyridostigmine pyrilamine pyrimethamine pyrrolidone
        quazepam quetiapine quinagolide quinapril quinidine quinupristin quizartinib rabeprazole racecadotril ractopamine raltegravir raltitrexed ramipril
        ramucirumab ranelate ranibizumab ranitidine ranolazine rapeseedamide rasagiline rasburicase ravulizumab raxibacumab razoxane reboxetine regorafenib
        relatlimab relebactam relugolix remdesivir remibrutinib Remicade remifentanil remimazolam repaglinide repotrectinib reslizumab resmetirom retapamulin
        reteplase retifanlimab retigabine reviparin revumenib rezafungin Rhinocort ribavirin ribociclib rifabutin rifampicin rifamycin rifaximin rilonacept
        rilpivirine riluzole rilzabrutinib rimantadine rimegepant rimexolone rimonabant riociguat ripretinib risankizumab risedronate risedronic Risperdal
        risperidone ritlecitinib ritodrine ritonavir rituximab rivaroxaban rivastigmine rizatriptan Roaccutane robenacoxib Rocephin rocuronium rofecoxib
        roflumilast rolapitant romiplostim romosozumab ronidazole ropeginterferon ropinirole ropivacaine rosiglitazone rosuvastatin rotigotine roxadustat
        rozanolixizumab rubefacient rucaparib rufinamide rupatadine rutosides ruxolitinib ryeqo sacituzumab sacrosidase sacubitril safinamide salbutamol
        salicylamide salmeterol samidorphan sapropterin saquinavir sarecycline sarilumab satralizumab saxagliptin Saxenda scopolamine sebelipase secnidazole
        secobarbital secukinumab selegiline selpercatinib selumetinib semaglutide senna sennosides Septrin Seretide sermorelin Seroquel Seroxat serrapeptase
        sertaconazole sertindole sertraline sevabertinib sevelamer Shelcal sibeprenlimab sibutramine sildenafil silodosin siltuximab simalcite simeprevir
        simeticone simvastatin Sinemet sinensis Singulair siponimod sirolimus sitagliptin sitaxentan sitosterol sodiumphos sofosbuvir solifenacin somapacitan
        somatorelin somatrogon sonidegib sonrotoclax sorafenib sotagliflozin sotalol sotatercept sparsentan spesolimab Spiriva spironolactone stanozolol
        stavudine sterculia stibogluconate stiripentol streptodornase streptomycin subgallate sucroferric sufentanil sulbactam sulbutiamine sulconazole
        sulfacetamide sulfachlorpyridazine sulfadiazine sulfadimethoxine sulfadoxine sulfamethoxazole sulfamethoxypyridazine sulfapyridine sulfasalazine
        sulfate sulfates sulfathiazole sulfide sulfinpyrazone sulfonate sulfoxide sulfur sulindac sulopenem sulphate sulpiride sultiame sumatriptan sunitinib
        sunvozertinib sutimlimab suxamethonium Symbicort tacalcitol tacrolimus tadalafil tafamidis tafasitamab tafenoquine tafluprost talazoparib
        taletrectinib talquetamab Tamiflu tamsulosin tapentadol tarlatamab tartrazine taurolidine tazarotene tazobactam Tazocin tebipenem teclistamab
        tedizolid teduglutide tegafur Tegretol teicoplanin telaprevir telbivudine Telfast telisotuzumab telithromycin telmisartan telotristat temazepam
        temocillin temoporfin temozolomide temsavir temsirolimus tenecteplase teneligliptin tenidone tenofovir tenoxicam teoclate teplizumab tepotinib
        teprotumumab terazosin terbinafine terconazole terfenadine teriflunomide teriparatide terizidone terlipressin terpin tesamorelin testolactone
        tetrabenazine tetracaine tetracosactide tetracycline tetradecyl tetrahydrochloride tezacaftor tezepelumab thalidomide theophylline thiamine
        thioridazine thiosulfate thonzylamine Thyronorm thyroxine tiabendazole tiagabine tiaprofenic tibolone ticagrelor ticarcillin ticlopidine tigecycline
        tildrakizumab tilmanocept tiludronic timolol tinidazole tinzaparin tioconazole tioguanine tiopronin tiotropium tipiracil tipranavir tirbanibulin
        tirzepatide tislelizumab tisotumab tivozanib tizanidine tobramycin toceranib tocilizumab tocofersolan tocopheryl tofacitinib tolcapone tolfenamic
        tolnaftate tolterodine tolvaptan Topamax topiramate topotecan torasemide toremifene toripalimab torsemide tosilate tovorafenib trabectedin
        tralokinumab tramadol trametinib trandolapril tranexamic transmisson tranylcypromine trastuzumab travoprost tremelimumab trenbolone treosulfan Tresiba
        tretinoin triamcinolone triamterzide triazolam tricaine trichlormethiazide triclabendazole triclofos triclosan trientine triethylamine trifarotene
        trifluoperazine trifluridine trihexyphenidyl triisopropanolamine trilaciclib trilostane trimeprazine trimetaphan trimetazidine trimethobenzamide
        trimethylamine trimipramine trimoxazole trinitrate tripelennamine tripotassium triptorelin trisilicate trolamine trometamol tromethamine tropicamide
        tropisetron tropolone trospium tucatinib tulathromycin tylosin tyloxapol ublituximab ubrogepant ulipristal umeclidinium umirolimus undecanoate
        undecenoates upadacitinib urofollitropin ursodeoxycholic ustekinumab vaborbactam vadadustat valacyclovir valandestradiol valbenazine valdecoxib
        valerate valganciclovir Valium valproate valproic valrubicin valsartan Valtrex vamorolone vancomycin vandetanib vardenafil varenicline vasopressin
        vecuronium vedolizumab velpatasvir vemurafenib venetoclax venlafaxine Ventolin verapamil vericiguat verteporfin Viagra vibegron vigabatrin vilanterol
        vildagliptin vilobelimab viloxazine vimseltinib vinblastine vindesine vinorelbine viron vismodegib voglibose Volini Voltaren Voltarol vorasidenib
        voriconazole vortioxetine voxilaprevir vutrisiran warfarin Wegovy Xarelto xipamide xylazine xylometazoline yohimbine zafirlukast zalcitabine zaleplon
        zanamivir zanidatamab Zantac zanubrutinib zavegepant zenocutuzumab Zerodol ziconotide zidebactam zidesamtinib zidocapt zidovudine ziftomenib
        zilganersen Zinnat ziprasidone Zithromax Zoladex zolbetuximab zoledronic zolmitriptan Zoloft zongertinib zonisamide zopiclone zotepine Zovirax
        zuclopenthixol zuranolone Zyprexa Zyrtec
        """.split(whereSeparator: \.isWhitespace).map(String.init)
    }

    /// Real words so close to a listed one that they would be changed into it.
    static var lookAlikes: [String] {
        """
        abetalipoproteinemia ablatio acatalasemia acenocoumarin acetohydroxy acetonuria acetopromazine acetylcellulose acetylcystein acetylpromazine
        acrofacial acromegaloid acrosin actal actinomycin adenomatosis adenomectomy adrenalone adysplasia aeruginosin aethimizole akrosin alaryngeal
        aleukaemic aleukemic allobarbital allophanamide alphanine alprazolan altacaine alveoloplasty amacrine amidotransferase amidronate amiksin
        aminolevulinic aminophyllin aminopropane aminopyrine aminosalicylate amixin amodimethicone amphetaminil amphotropic ampullar amyxin anacrotic
        anaerococcus analgetic analyze anastatica anazolene androstanolone androstenolone anesthetic aneurysma angioblastic angioendothelioma angiomatoid
        anocithesia anoscopic antifertility antihistidine antihistone antithymosin antril aortography apexification apophysial arbuscula aregenerative
        arterialization arteriopathy arthrographic arthropathia articulata aryltransferase asiatica asparaginate aspartase asparto aspartokinase aspergillin
        atelencephalic athymic atrophia atrophie avermectin azetidine azthreonam balanine balanites behaviorally benzhydramine benzilate benzimidazol
        benzimidazole benzindamine benzolamide benzoxazine benztropine benzylate benzylguanidine benzylpenicillinase benzylpenicilloyl besylate bethanecol
        bilaterian biphosphonate bipyridine bisulfite bondronat bromocryptin bronchioalveolar bronchioloalveolar broncholytic butabarbital butadione
        butoxamine calculosis calprofen camsylate candidal cannabidiolic capromycin capsella carbamazine carbeneoxolone carbimide carbocysteine carboxamido
        carbutamide cardiotoxic carnea carticaine cataracta categorization cauterization cavalla cefatriaxone cefepim cefoperazon cefotaxim ceftotan celestone
        cellugyrin cephalosporium cephotaxim cephradine ceratitis cerebelum cerebromacular cervically cetacaine cetostearyl cetylpyridium chelidonium
        chenodeoxycholate cheval chinese chloramiphene chlorazepate chlorimipramine chlormethiazole chlornitromycin chloroacetate chlorocholine chloroethane
        chloromethane chloropropane chlorphenamidine chlorphthalidolone choleic cholestanoic choriogonadotrophic choriogonadotropic chromomycin chrysin
        chymase cilodex ciloprost cinarizine cingular cinoxacin claritin clidinium clindacin clinidine clomocycline clothiapine clotiazepam cloticasone
        coamoxiclav colchiceine colica colicine coproporphyrinogen cordia corectomy cornual coronally coronaria cortexone corticomedial corticool cortizone
        crepitans cricoarytenoideus cromoglycate cruciata cryptorchism culdoscopic curatoderm cyclobarbital cyclophosphane cyclothiazide cystamine
        cysteinamine cystineamine cystometric cytomegaloviral cytometer cytometric cytopathology danizol danthron debrisoquin decidual degeneratio
        dehalogenase dehydrogesterone deoxyribosyltransferase deoxyuridine depolarization desensitization desferriferrioxamine desoxymethasone destomycin
        desynchronization diammine dicarbonate dicarboximide dichlofenal dichlofenamide dichlorobenzene dichlorobenzoic dichlorophenyl dichloroxacillin
        dicloxaciclin dicloxacycline dicrofenac dicycloverin dicysteine didecyl diepoxide diethylamino diethylnitrosamine dihematoporphyrin dihydrallazine
        dihydride dihydrocholesterol dihydrocodeinone dihydroergotoxine dihydromorphine dihydrotachysterin diimethiconol diisethionate diisopyramide
        dimethicone dimethiconol dimethylaminopropionate dimethylaminopropyl dimethylene dimethyllauramide dimethylsulfate dinitrogenase diodoxyquinoline
        diphenylhydantoin diphenylhydramin diphenylhydramine dipivefrin diprenorphine disilicate disorganization disphosphate disuccinate disulphonate
        docetaxol dyssynergy eclosion edentata edisylate elagolix electrokymography emmental enalaprilat enalaprilic enanthate enclomiphene endocrinologic
        endoneurium endothelin endrofloxicin enterochromaffinlike entodermal epicondylus epilepsia epiphysial ergotaminine erythrodermic erythroleukemia
        erythrorhizon erythrosine esophageally esophagus estradiol etanidazole etesevimab ethamsylate ethanedial ethaverine ethenediamine ethimizole
        ethinamate ethinylestrenol ethioniamide ethosuccimid ethosulfate ethoxyethanol ethoxylate ethoxylated ethylbutyrate ethylcellulose ethyleneimine
        ethylenimine ethymisole ethynodiol ethynyltestosterone etodolic etofylline eventration ezetrol farxiga fasciectomy fecal feminization femorally
        fenitoin fenmetrazin fenoximone ferrioxamine ferumoxsil fiber fibrillarin fibroatheroma fibroidectomy fibroodontoma fibulare fimbriae fimbrial fissura
        fixational flufenazin flumazepil flumethasone fluoritop fluoroethylene fluoruracil flupenthixol folica fonazine fosenopril fucosyltransferase
        funduscope funiculitis furazolidine fursemide fusafungin galanthamine gallamine galprofen gammaglobulinaemia gammaglobulinemia gancyclovir gastroc
        genealogic glandulosa glucosuria glucuronide glutaminase glutaminate glutaminic glutaminyl glutardialdehyde glycan glyceraldehyde glycerolphosphate
        glycerophosphatase glycosidase glycosyl glycosylase glycosylated gonadotropic gonorrheal granulosus guthimine guthymine gutimine habenula
        haemagglutinating haemagglutinin haematomal haemochromatotic haemodiafiltration haemolytica haemolyticus haemophilius haemopoietic halobetasol
        hamamelose hemagglutinating hemagglutinin hematomal hematopoetic hematopoietic hematopoietin hematoporphyrin hemiataxia hemobilia hemochromatosis
        hemochromatotic hemodiafiltration hemodialyser hemodialyzer hemoglobulin hemophiliac hemopoietic hemorrhoidal hemorrodil hemostasis hemothorax
        hesperadin hesperetin hexadecanamide hexamethonium hexamidine hexanicotinate hexobarbital hidrosadenitis hirsuties histaminase histidinal histidinase
        histidinate histidinol histiocytoid histopathologic homatropaire humoral hyalinosis hydrocil hydromorphon hydrophilus hydroxycarbonate
        hydroxychlorochin hydroxycobalamin hydroxycortisone hydroxydione hydroxyleucine hydroxylysine hydroxylysyl hymetellose hyoglossal
        hyperbetalipoproteinemia hypercholesteremia hypercorticism hyperglycinaemia hyperglycinemia hyperintensity hypermetria hypermobile hyperoxic
        hyperprolinaemia hyperprolinemia hyperreactivity hypertensinogen hypertriglyceridemic hypodontia hypoglossus hypophosphatasia hyposensitization
        hypotony idiopathetic imidazolin imidazolium immuneglobulin immunomodulation immunophilin immunoprecipitate incontinentia indoleamine infraspinous
        insulinaemic insulinemic interaural interchromatin intermittens interpositum intertragic intertrial intracavernous intracerebellar intracorneal
        intracoronal intraduct intrafascial intravasal intravital iodipamide iodization iodoacetate iodothyronine iodoxamid iofetamine ioglycamide ipriflavone
        iremia ironorm isethionate isoetretin isofosfamide isophosphamide kapurimycin keratocyst keratodermia keratolysis ketamin ketimine ketocid
        ketoglutaric ketoreductase kinamycin kinesthetic kynurenate labetolol labyrinthus lanatus lantibiotic lasoride leiomyosarcoma lentiviral leucocytic
        leucomycin leukemic leukocyte leukostasis levacetylleucine levobupivac levoglucosan levomeprazin levomethadone levopromazine lincosamide linitis
        lipoblastoma lipocaine liposarcoma lipoxygenase loculated loculation lopace lumbarsacral lusutrombopag luteinizing luxation lymphangioendothelioma
        lymphomatosis lysosomally lysurid madia magness malariae mallear mammectomy maphenid mastocytoma meclizine meclocycline medifoxamine medio medullaris
        mefenaminic meksamine melastatin melioidosis meltus meningism meningitec meningitidis menthoxy mentum mepirizole merphalan mesoectodermal mesothelin
        metacarpale metaclopramide metamfetamine metamizol metamizole metatarsale methamizole methanolamine methisazone methobromide methopyrapone methoxyl
        methylamphetamine methylchlorethamine methyldopate methylhydantoin methylpyridinium methylsulfate methylsulfonate methylsulfone methylsulphate
        methyltransferase methypranol metisazone metomidate mexamine mexiletene microsporum microvesicle miloxicam mitozantrone moclobamide monascus
        monoblastic monoethanolamine monoglucoside monophasic monostotic monosulfide monozide mucociliary multipotential multisystem multisystemic muzolimine
        mycalolide mycoplasmal mycotoxicosis myelinating myeloblastic myocarditic myoglobinuria myographic myosatellite nalgesic nalidixin nebramycin
        neisserial nephritogenic nephrologic nephropathia neral neurabin neuroectoderm neuroligin neuronitis neuronopathic neuronopathy neurosecretion
        neutraphor nicotinamidase nifedipin nigro nitroimidazole nonadrenergic nonenamide nonoxynol normetadrenaline noxythiolin nyctanthes nycturia
        occipitalis octadecanamine ocytocin oenanthate oesophageally oftalmolosa oligozoospermia omoconazole oncodevelopmental onychocutaneous
        onychoosteodysplasia optoacoustic organize organized ornipressin osteochondral osteodystrophia osteopathia osteopetrosis osteum otolaryngologic
        overutilization oxaydo oxazoline oxazolone oxepin oxfendazole oxolamine oxoreductase oxyamphetamine oxyde oxyethylene oxygenase oxytocic oxytoxin
        oxytropis oxytryptophan palpitin panthenol panthenyl paracentral parakeratosis parasitosis parathyrin paresthesia parietally patellectomy pediarix
        pediatric pediculus pedunculated penicillic penicilloyl pentacin penthiobarbital pepperminn percarbonate perforatum periacqueductal periaquaductal
        periarteritis pericardially pericarpium pericentriolar periciazine perinal peritoneally peritraumatic phenazine phenbendasol phenethylamine
        phenmetrazine phenopromin phenoterol phenoxyethyl phentanyl phenylbarbital phenylborate phenylenediamine phenylpro phenylpropyl phleomycin
        phonocardiography phosphamide phosphatidylinositide phosphonomycin phosphostigmine phototropin phytonadione phytosterol phytosteryl phytotherapy
        picosulfurate pipenzolate piperazin piperazinyl pipercillin piperidin pipothiazine pirindopril pituitrin plasmacyte plasmacytic pleoptic
        pleurocentesis pleuroperitoneal podiatric podophyllin polvidone polycosanol polycystin polydnavirus polymerization polyprotein polysulfated
        polysulfide polysulphate pontocerebellar porokeratosis porphyra porphyrinogen posteroinferior posterolateralis postneonatal pramipexol pramiverine
        pramosone precatheterization prednacinolone prednazoline preneoplastic preotic prindolol procalamine procentra progastrin proladone prolastin
        prometryne promyelocyte propanil propanolol propanone propenyl propheniramine propynol propyperone propyphenazone prostanoic protaminase protamone
        proteinopathy prothionamide prothrombinase protionamide protoporphyrinogen proxanol pseudomonal pseudomonic psidium pteridium pterygoideus pulpectomy
        pulvinal purpurea pyrenzepine pyridinol pyrimidone pyrocarbonate pyrogastrone pyrrocaine pyrrolidinone pyrrolomycin pyrus quinaldine racemethionine
        ranitidin reflexa regia rehospitalization remodulin renally renolazine repolarization resmethrin resynchronization reticuloid retin retinally
        retinoate retinopathic retinyl rhamnoglucoside rheumatac rhinall riamantadine ribosyltransferase ribovirin roxicodone rubrospinal sacrococcygeus
        sacubitrilat sandoglobulin scariosus schistosomicide schizencephaly scleredema sclerodermia sclerodermic scleroedema sclerosant segmentum
        semimembranous semitendinous septally septata septated septostomy serositis serotherapy sialis sialoadenitis siliq simethicone sirenomelia sitostanol
        sitosteryl solfenacin sophoridine sparfloxacin spinalisation spinalization spirolactone splenomegalic spondylisthesis spondylitic stanazolol
        sterylsulfatase sthetic streptolysin streptomyces streptonivicin streptothricin striatally strogen subcarbonate subclavia subclavius subinternal
        submucosus subthalamus subungual sulfadiamine sulfadimethyloxazole sulfamethoxypyrazine sulfamethylisoxazole sulfanilylurea sulfapyridazine sulfinate
        sulfonated sulformethoxine sulformetoxine sulfotransferase sulperide sulphapyridin sulphapyridine sulphate sulphorthodimethoxine sulphotransferase
        sulpyrine sulthiame superactivity superfusion supraspinous suprasternal sutent sycosis synaptosomal synesthesia synovialis syringomyelus taxoid
        tecentriq telodiencephalic temik terfenadin terfenidine terlypressin terreus tertroxin testicularly testotoxicosis tetraiodothyronine tetrakain
        tetrasilane theophyllamine theophyllinate thioacetate thioguanine thiolactone thiophosphamide thiosulfinate thiosulphinate thoracica throid
        thrombasthenia thrombocytic thrombophlebitic thyreotropin tibiale tibially tibiofemoral tobia tocography tocophersolan todralazine tomograph
        tomotherapy tomoxetine topectomy torovirus tosylate tracheally trachelectomy tracrium transamidase transamine transcarbamoylase transversalis
        traumatology treponeme treponemic tribavirin trichloromethiazide trichothecium tricuspidata trienbolone trifluopromazine trifluoridine
        trifluoroperazine trifluperazine triglyceridase trihydrochloride trihydrogen trimellitic trimethaphan trimethylene triphosphatase troclosene trolactin
        tromantadine trophamine tropium tumor tylosine tyrosin ulnare umbilicalis unoprostone urbanization urethrally ursodeoxycholate vasodepressor
        vasopressinase vectorcardiography ventricularis ventricularly ventroposterior venula versiclear vertigon vesiculation vesiculitis vestibulum
        vibramycin vinbarbital vinblastin vindesin vistamethasone vitellin vitreus vocalization voclosporin xylaxine zimelidine zirtek zostera zuclomiphene
        zygomaticus
        """.split(whereSeparator: \.isWhitespace).map(String.init)
    }
}
