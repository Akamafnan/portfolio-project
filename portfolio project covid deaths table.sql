--LEVEL 1
--1. cek lokasi, tanggal, total kasus, kasus baru
SELECT location, date, cd.total_cases, new_cases  
FROM CovidDeaths cd
WHERE continent is not null

--2. cek lokasi, tanggal, total kasus, kasus baru di indonesia
SELECT location, date, cd.total_cases, new_cases  
FROM CovidDeaths cd
WHERE continent is not null and location like 'Indonesia'

--LEVEL 2
--1. cek persentase kematian di indonesia
SELECT date, cd.total_cases, cd.total_deaths, (cd.total_deaths*100.0/cd.total_cases)  as Persentase_Kematian  
FROM CovidDeaths cd
WHERE continent is not null and location like 'Indonesia'

--2. cek total kematian dan diurutkan 10 terbanyak
SELECT location, MAX(CAST(cd.total_deaths AS INT)) as max_total_deaths
FROM CovidDeaths cd 
WHERE continent is not null
GROUP BY cd.location
ORDER BY max_total_deaths DESC 
LIMIT 10

--LEVEL 3
--1. join table coviddeaths dan covidvaccinations untuk cek lokasi, tanggal, kematian baru, total kematian, dan vaksinasi baru
SELECT dea.location , dea.date, dea.new_deaths, dea.total_deaths, vac.new_vaccinations   
From CovidDeaths dea
JOIN CovidVaccinations vac
	on dea.location = vac.location 
	and dea.date = vac.date
ORDER BY 1,2

--2. menggunakan cte(common table expression) untuk cek penduduk indonesia yang sudah menerima vaksin secara total
with persentase_divaksin as (
	SELECT location, MAX(CAST(cd.people_vaccinated  AS INT)) as total_tervaksin, cd.population 
	FROM CovidDeaths cd 
	GROUP BY location, cd.population 
)
SELECT location, (total_tervaksin*100.0/population) as persentase_vaksin
FROM persentase_divaksin

--LEVEL 4
--1. menggunakan sum over untuk menjumlah total vaksinasi BERJALAN(rolling sum) setiap negara
SELECT dea.continent, dea.location , dea.date, dea.population, vac.new_vaccinations, SUM(CAST(dea.new_vaccinations AS INT)) OVER (partition by dea.location order by dea.location, dea.date)   
From CovidDeaths dea
JOIN CovidVaccinations vac
	on dea.location = vac.location 
	and dea.date = vac.date
ORDER BY 1,2