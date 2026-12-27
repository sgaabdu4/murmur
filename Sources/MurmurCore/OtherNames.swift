/// Common names. When Parakeet writes one of these, it is someone else, not a mishearing of a listed name.
enum OtherNames {
    static let all: Set<String> = Set(
        """
        aaliyah aamir aaron abbas abdullah abdulrahman abel abner adam adeel adele adil adlai adnan adrian afzal agatha ahmad ahmed ahmet
        ahsan aiden aimee aisha akbar akram alain alan alana alastair albert alberto alec aled alejandro alex alexa alexander alexis alf
        alfie alfred alia alice alicia alima alina alison aliyah allan allen alvin amal amanda amani amarth amber amedeo amelia ami amigo
        amin amina aminah amir amira amjad ammar amos amy ananya anas anatole anatoly anderson andre andrea andreas andrew andries andy
        angela angus anil anisa anita ann anna annard anne annie anthony anton antonella antonio antony anwar aqil archie ariel arif arjun
        arlene arne arnold arshad art arthur arun asad ashif ashley asif asim asma atif audrey ava avery axel ayaan ayah ayesha ayman ayub
        azhar aziz aziza barbara barbra barney barrett barrio barry bart barton bashir basim bea beckie becky belinda ben benjamin benson
        bernard bernie bert bertrand beth bethany betsy betty beverly bilal bill billie billy bjorne blaine blair blake blayne bob bobbie
        bobby bonnie boyce boyd brad bradford bradley brandi brandon brandy brenda brendan brender brent bret brett brian briggs brodie
        brooke bruce bruno bryan bryce bucky bud bushra butler byron caitlin caleb callum calvin cameron carisa carl carla carlo carlos
        carol carole caroline carolyn carsten carter cary case casey casper catherine cathrin cathryn cathy cecilia celeste celia charleen
        charlene charles charley charlie charlotte chet chip chloe chris christian christie christina christine christofer christophe
        christopher chuck cindie cindy claire clara clare clarence clarissa clark claude claudette claudia claudio clay clayton clem
        clement cliff clifford clive cloe clyde codie cody cole coleen colin collin connie connor conrad corey cory courtney craig cris
        cristi cristina cristopher curt curtis cynthia cyrus daisy dale dalia dalton damon damone dan dana dani daniel daniele danielle
        danish dannie danny darci daren darin darrell darren darryl daryl daud dave david dawn dawson dawud dean deb debbie debi deborah
        declan deepa deepak deirdre del delbert denis dennis derek devon dewey diana diane dick dieter dimetry dimitry dina dion dirk
        divya dominic dominick don donal donald donn donna donne donnie donovan dori dorian dorothy dory doug douglas doyle drew duane
        duke duncan dustin dwayne dwight dylan earl earle earnie ebrahim eddie eddy edgar edith edmond edmund eduardo edward edwin ehsan
        eileen elaine eleanor elena eli elias elijah eliot elisa elisabeth eliza elizabeth ella ellen ellie elliot elliott elric elsa
        elvis elwood emaan emil emily emma emmett emran eric erick erik erin ernest ernie ernst erwin esa ethan eugene eva evan evelyn
        everett evie fahad fahim fahmida faisal faizan farah farhan farid farida faris farooq farouk fatima fatimah fawad fay fayaz felix
        finlay finn firdaus fletcher florence floria florian floyd frances francis francisco francois frank franklin fred frederic
        frederick freya fritz gabriel gabriella gail gale galen gary gavin gemma gene geoff geoffrey george georgia gerald gerard 
        ghazi ghulam gideon gigi gil giles gill gilles ginny giovanni gita glen glenn glynn gordon grace graeme graham grant granville
        greg gregg gregge gregor gregory gretchen griff guido guillermo gunnar gunter guy gypsy habib habiba hadi hafiz hafsa hakim hal
        haleem haleema halim halima hamid hamilton hamza hana hanif hank hans haris harith harmon harold haroon harriet harris harry
        hartmann harun harv harvey hasan hashim hasim hasina hassaan hassan hayley hazel heather hector heidi hein heinrich heinz helen
        helge henry herb herbert herman herve hiba hienz hilda hillary hillel himawan hina hira hirofumi hirotoshi hiroyuki hitoshi hohn
        holly hon honzo horst hotta howard hsi hsuan huashi hubert huda huey hugh hughes hugo hui humaira hume hunter hurf husain hussain
        hussein hwa ian ibrahim idris ihsan ikram ilya ilyas ima imaan imad imogen imran inaya indra iqbal iqra ira irfan irvin irving
        irwin isa isaac isabel isabella isabelle ishaq isidore isla ismail israel izchak izumi izzy jaber jabir jabril jack jackye jacob
        jacobson jacques jade jafar jagath jaime jake jakob jalal jamal jameel james jamie jamil jamila jan jane janet janice janos jared
        jarl jarmo jarvis jasmine jason javed jay jayant jayden jayesh jean jeanette jeanne jeannette jeannie jeany jef jeff jeffery
        jeffie jeffrey jelske jem jenine jenna jennie jennifer jenny jerald jeremy jerome jerrie jerry jesper jess jesse jessica jesus
        jianyun jibril jill jim jimmy jin jinchao jingbai jinny jiri jisheng jitendra joachim joanna joanne jochen jock joe joel johan
        johann john johnathan johnnie johnny jon jonathan jones jong joni joon jordan jorge jos jose joseph josh joshua josip joubert
        joyce juan judge judith judy juergen juha julia julian juliane julianto julie juliet julius jun junaid june jurevis juri jussi
        justin jwahar kabir kadir kaitlyn kaj kamal kamel kamil kamiya kanthan kareem karen kari karim karima karl kashif kasim kate
        kathleen kathryn kathy katie kavita kay kayla kayvan kazuhiro kee kees keira keith kelly kelvin kemal ken kenn kenneth kent kenton
        kerri kerry kevan kevin kevyn khadija khalid khalida khalil khan kieran kiki kikki kim kimberly kimmo kinch king kiran kirk
        kirsten kit kitty klaudia klaus knapper knudsen knut knute kolkka konrad konstantinos kory kris kristen kristi kristian kristin
        kriton krzysztof kuldip kurt kusum kyle kylo kyu kyung laila lakshmi lana lance lanny lar larry lars latif laura laurel lauren
        laurence laurent laurianne laurie lawrence layla lea leads leah leanne lee leif leigh leila leith len lenny lenora leo leon
        leonard leora les leslie lester leung lewis lex lexi liam liber lievaart lila lily lin lina linda linder lindsay lindsey linley
        lisa list liyuan liz liza lloyd lois lonhyn lord loren lorenzo lori lorien lorraine lou louie louiqa louis louise loukas lowell
        loyd lubna luc lucas lucifer lucius lucy lui luis lukas luke lum luqman lydia lyndon lynn lynne lynnette maarten mac maddie madiha
        madison magnus mah maha mahdi mahesh mahmood mahmoud maisie majid major malaclypse malcolm malik malloy malus manavendra manjeri
        mann manny manolis mansoor manuel mara marc marcel marci marcia marco marcos marcus marek margaret margie margot marguerite maria
        mariam marian marie marilyn mario marion mariou mark markus marla marlena marnix marsh marsha marshall martha martin marty martyn
        marvin marwa mary maryam masanao masanobu mason masood mat matilda mats matt matthew matthias matthieu matti maureen maurice max
        mayo mazin mechael meehan meeks meera megan mehdi mehrdad melinda melissa merat merril merton metin mia micah michael micheal
        michel michelle michiel mick mickey micky miek mikael mike mikey miki miles millie milner milo miltos mina miriam miriamne mitch
        mitchell moe mohamed mohammad mohammed mollie molly mongo monica monty moore moosa moran morgan morris morton moses mosur mott
        mubarak muhammad mujahid munir murat murph murray murthy musa mustafa mustafah mwa myrick myron mysore nabeel nabil nabila nadeem
        nadia nadim nadir naeem naila naim naima najma nancy nanda naomi naoto naren narendra naresh nasir nasreen natalie natasha nate
        nathan nathaniel natraj naveed nawaz nazia nazir neal ned neha neil nelken neville nguyen nhan niall niamh nichael nicholas nici
        nick nicolas nicole nicolette nicolo nida niels nigel nikhil nikolai nils nimra nina ning ninja nisha noah noam noemi noor nora
        norbert norm norma norman nou noura novo novorolsky nur ofer olaf old ole oleg oliver olivia olivier olof olson omar orville osama
        oscar oskar osman owen ozan pablo page paige pam pamela panacea pandora panos pantelis panzer paola part parveen pascal pat
        patrice patricia patricio patrick patty paul paula pedro peggy penny per perry pete peter petr phil philip philippe phill phillip
        phiroze phoebe pia piercarlo pierce pierette pierre piet piete pieter pilar pilot pim ping piotr pitawas plastic polly pontus
        pooja poppy pradeep prakash pratap pratapwant pratt pravin presley pria price priya qasim raanan rabia rabin rachel radek rafael
        rafid rafik rafiq raghu ragnar raheem rahim rahima rahma rahul raif rainer raj raja rajarshi rajeev rajendra rajesh rajiv rakhal
        ralf ralph ram ramadoss raman ramanan ramesh ramiro ramneek ramon ramsey rand randal randall randell randolph randy rania ranjit
        raphael rasheed rashid rathnakumar raul ravi ravindran ravindranath ray rayan rayhan raymond raza real rebecca reece rees rehan
        rehana reid reiner reinhard renu revised rex reza rhonda rhys riaz ric ricardo rich richard rick ricky rik ritalynne ritchey riyad
        rizwan rob robbin robert roberta roberto robin robyn rod rodent roderick rodger rodney roger rogue rohan rohit roland rolf rolfe
        romain roman ron ronald ronni root rosie ross roxana roxane roxanne roxie roy rubina ruby rudolf rudolph rudy rukhsana rupert russ
        russell rusty ruth ryan saad sabah sabina sabir sabrina sadaf sadia sadie sadiq saeed safa safiya sahar sahil said saif saify
        saiid saima saira sajid sajida sal salah salam saleem saleh salena salih salim salima salina sally salma sam samad samantha sameer
        samia samina samir samira samuel sana sanaa sanand sanche sandeep sandip sandra sandy sanford sangho sanity sanjay sanjeev sanjib
        santa saqib sara sarah sassan saul saumya scarlett scot scott sean sedat sedovic seenu sehyo sekar selena selim selina selma selwyn
        serdar serena sergeant sergei sergio sergiu seth seymour shabana shabir shabnam shadow shafiq shah shahid shahida shahzad shai
        shaila shaima shaista shakeel shakil shakir shamim shams shana shane shania shankar shannon sharada sharan shari sharif sharifa
        sharna sharon shatter shaun shauna shaw shawn shayla shayna shazia shean sheikh sheila shel shelley shelly shereen sherman sherri
        shiraz shireen shirin shirley sho shona shutoku shuvra shyam sian sid siddiq sidney sidra siegurd sienna sigurd simon simone
        sinead siping sir sjaak sjouke skeeter skef skip slartibartfast socorrito sofia sofoklis sohail son sonja sonny soohong sophia
        sophie sorrel space spass spencer spike spock spudboy spy spyros sri sridhar sridharan srikanth srinivas srinivasan sriram
        srivatsan ssi stacey stacy stagger stan stanislaw stanley stanly starbuck steen stefan stella stephan stephanie stephe stephen
        stevan steve steven stewart straka stu stuart subra sue sugih suhail sulaim sulaiman suleiman sultan sumaya sumayyah sumitro
        summer sundar sundaresan sunil sunita suresh surya susan susanne susumu suu suwandi suyog suzan suzanne svante swamy syd syed
        sylvan syun tad tahir tahira tahsin tai taimur tait takao takayuki takeuchi tal talha talib tamim tammy tanaka tandy tanvir tanya
        tao tara tareq tariq tarmi tasneem taurus tayyab ted teresa teri teriann terrance terrence terri terry teruyuki thad tharen the
        theo theodore thierry think thomas those thuan tiefenthal tiffany tigger tim timo timothy tina tobias toby todd toerless toft
        tolerant tollefsen tom tomas tommy tony tor torsten toufic tovah tracey tracy tran travis trent trevor trey triantaphyllos tricia
        troy trying tuan tuna turkeer tyler ubaid umair umar umer uri urs usama usman uthman vadim val valentin valeria valerie van vance
        vanessa varda vassos vaughn venkata vern vernon vic vice vick vicki vickie vicky victor victoria vidhyanath vijay vikram vilhelm
        vince vincent vincenzo vinod vishal vistlik vivek vladimir vladislav wade waleed walid walt walter waqar warren waseem wasim wayne
        wendell wendi wendy werner wes will william willie willow wilmer wilson win winnie winston wolf wolfgang woody xena yahya yaqub
        yasin yasir yasmeen yasmin younis younus yousef yousuf yunus yusuf yvonne zach zahid zahida zahir zahra zaid zain zaina zainab
        zakariya zakir zara zayd zayn zaynab zeeshan zia zina zoe zubair zuhair zulfiqar
        """.split(whereSeparator: \.isWhitespace).map(String.init))

    static func isSomeoneElse(_ heard: String, than name: String) -> Bool {
        all.contains(heard.lowercased()) && Sayings.sound(heard) != Sayings.sound(name)
    }
}
