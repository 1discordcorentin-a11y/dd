-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__lightning_main.lua
local H = ...
local abs = H.abs
local band = H.band
local bnot = H.bnot
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[30] = f2i(r4)
		else
			K[30] = 0
		end
		if (not K[5]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.ScaleAttr[4]
			r2 = A.RandomAttr[2]
			r7 = (r1 + D[2][4])
			r8 = A.RandomAttr[3]
			r9 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r12 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r15 = (r7 * r7)
			r16 = (r15 * 0)
			r15 = (r16 * 0.5)
			r17 = (r15 * 0)
			r15 = (r16 * 0.5)
			r18 = (r15 * (-1))
			r15 = (r16 * 0.5)
			r16 = (r15 * 0)
			r15 = fma(r7, r9, r17)
			r9 = fma(r7, r10, r18)
			r18 = fma(r7, r11, r16)
			r11 = fma(r15, r5, r12)
			r15 = fma(r9, r5, r13)
			r13 = fma(r18, r5, r14)
			r18 = (r4 * 2.0)
			r5 = (r11 * D[4][1])
			r14 = (r2 * 2.0)
			r9 = floor(r18)
			r18 = (r8 * 2.0)
			r12 = floor(r14)
			r14 = fma(r15, D[4][2], r5)
			r5 = floor(r18)
			r18 = (r3 >= 0.11999999731779099)
			r7 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0.15999999642372131)
			K[7] = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.11999999731779099))
			r3 = (r4 + r2)
			r16 = (r2 + r8)
			r10 = (r4 + r8)
			r17 = fma(r13, D[4][3], r14)
			r14 = (r11 * D[6][1])
			r19 = (r9 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r9 > 0.0)
			r9 = (r19 and 1.0 or 0.0)
			K[33] = (r17 + D[4][4])
			r17 = fma(r15, D[6][2], r14)
			r14 = (r5 < 0.0)
			r19 = (r14 and 1.0 or 0.0)
			r14 = (r5 > 0.0)
			r5 = (r14 and 1.0 or 0.0)
			r14 = (r12 < 0.0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r20)
			r20 = (r14 + r9)
			r9 = (r12 > 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = fma(r18, 12.999999813735482, 0.62000000476837158)
			r14 = fma(r18, 0, 1)
			r18 = (0.0 - K[33])
			r22 = (r18 + W[17][1])
			r18 = fma(r13, D[6][3], r17)
			r17 = (0.0 - r21)
			r21 = (r17 + r12)
			r12 = (0.0 - r19)
			r19 = (r12 + r5)
			r12 = abs(r22)
			r5 = (r12 == 0.0)
			K[15] = (r18 + D[6][4])
			r18 = fma(r7, (-0.62000000476837158), 0.62000000476837158)
			r12 = fma(r3, 0.5, (-0.5))
			K[22] = (r1 * 0.014355279354681791)
			r1 = fma(r16, 0.5, (-0.5))
			r16 = fma(r10, 0.5, (-0.5))
			r10 = (0.0 - K[15])
			r3 = (r10 + W[17][3])
			K[34] = fma(r7, (-1), 1)
			r10 = (r12 * 0)
			r12 = (0.0 - K[7])
			r17 = fma(r7, r12, r7)
			r12 = (r1 * 0)
			r1 = (r21 * 1)
			r21 = exp2(K[22])
			r7 = abs(r3)
			r23 = (r7 == 0.0)
			K[19] = (r23 and r5)
			r23 = fma(r10, 2.0, 0)
			r10 = (r16 * 0)
			r16 = (r20 * 1)
			r20 = fma(r12, 2.0, 0)
			r12 = (r19 * 0)
			r19 = fma(r14, r17, K[34])
			r14 = (r23 * r1)
			r1 = A.ScaleAttr[2]
			r7 = fma(r10, 2.0, 0)
			r10 = fma(r9, r17, r18)
			r9 = (r2 + (-0.5))
			r2 = (r20 * r12)
			r12 = fma(r21, 100.00009536752259, (-100.00009536752259))
			r21 = (r4 + (-0.5))
			if K[19] then
				r4 = (0.0 - K[15])
				r18 = (0.0 - W[17][3])
				K[20] = (r4 < r18)
			end
			r4 = (r7 * r16)
			r16 = (0.0 - K[33])
			r18 = (0.0 - W[17][1])
			r17 = (r16 > r18)
			K[13] = (r17 and K[19])
			r17 = (r8 + (-0.5))
			r8 = abs(r3)
			r18 = (r8 == 0.0)
			r8 = (((r18 and tobit(-1) or 0)) == 0)
			r16 = (((r18 and tobit(-1) or 0)) < 0)
			K[31] = fma(r2, (-2.0), r20)
			r2 = (r9 * 0)
			r9 = fma(r14, (-2.0), r23)
			r14 = fma(r4, (-2.0), r7)
			r4 = (r21 * 0)
			r21 = fma(K[7], 1.1399999856948853, r10)
			r10 = (r17 * 0)
			K[26] = fma(K[31], r12, r2)
			r2 = fma(K[7], 1, r19)
			r19 = fma(r9, r12, r4)
			r4 = (r6 * r21)
			r21 = fma(r14, r12, r10)
			r12 = (not r8)
			r8 = (r16 or r12)
			K[18] = (r5 and r8)
			if (not K[18]) then
				r5 = abs(r22)
				r8 = (r5 == i2f(2139095040))
				r5 = abs(r3)
				r16 = (r5 == i2f(2139095040))
				r5 = (((r16 and tobit(-1) or 0)) == 0)
				r12 = (((r16 and tobit(-1) or 0)) < 0)
				r16 = abs(r3)
				r10 = (r16 == i2f(2139095040))
				K[23] = (r10 and r8)
				if K[23] then
					r10 = (0.0 - K[15])
					r16 = (0.0 - W[17][3])
					r14 = (r10 < r16)
					r10 = ((r14 and tobit(-1) or 0))
				else
					r10 = 0
				end
				r14 = (0.0 - K[33])
				r16 = (0.0 - W[17][1])
				r6 = (r14 > r16)
				K[14] = (r6 and K[23])
				if K[23] then
					K[11] = bnot(r10)
				end
				r10 = (not r5)
				r5 = (r12 or r10)
				K[16] = (r8 and r5)
				if (not K[16]) then
					r8 = abs(r22)
					r5 = abs(r3)
					r12 = mx(r8, r5)
					r8 = abs(r22)
					r5 = abs(r3)
					r10 = mn(r8, r5)
					r8 = (0.0 - K[15])
					r5 = (0.0 - W[17][3])
					r6 = (r8 < r5)
					r8 = (r12 >= 16.0)
					r5 = r12
					r14 = r10
					if r8 then
						r16 = (r12 * 0.0625)
						r5 = r16
					end
					if r8 then
						r8 = (r10 * 0.0625)
						r14 = r8
					end
					r8 = (1.0 / r5)
					r5 = abs(r22)
					r22 = abs(r3)
					r3 = (r5 > r22)
					r22 = (r8 * r14)
					r8 = (r22 * r22)
					r14 = (r8 + 11.3353882)
					r5 = fma(r8, (-0.8233629465103149), (-5.67486715))
					r10 = fma(r8, r14, 28.84246826171875)
					r14 = fma(r8, r5, (-6.565555095672607))
					r5 = fma(r8, r10, 19.696670532226562)
					r10 = (r8 * r14)
					r8 = (1.0 / r5)
					r5 = (r22 * r10)
					r10 = fma(r5, r8, r22)
					r8 = r10
					if r3 then
						r3 = (0.0 - r10)
						r10 = (r3 + 1.57079637)
						r8 = r10
					end
					r10 = (0.0 - K[33])
					r3 = (0.0 - W[17][1])
					K[29] = (r10 > r3)
					K[28] = r8
					if r6 then
						r6 = (0.0 - r8)
						r8 = (r6 + 3.14159274)
						K[28] = r8
					end
					if K[29] then
						r8 = (0.0 - K[28])
						K[6] = (r8 + (-0.0))
					end
				end
			end
			r8 = (r2 * r1)
			K[32] = cos(r19)
			K[27] = sin(r19)
			K[12] = (r8 * D[3][3])
			r8 = (r11 * D[5][1])
			K[8] = cos(r21)
			K[9] = (r4 * D[3][2])
			K[10] = sin(r21)
			r21 = fma(r15, D[5][2], r8)
			K[24] = (K[8] * K[32])
			K[25] = (0.0 - K[10])
			K[21] = (K[27] * K[8])
			r8 = fma(r13, D[5][3], r21)
			K[17] = (r8 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[4] then
			r1 = i2f(K[30])
		end
		if (not K[5]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			r6 = ((r5 and tobit(-1) or 0))
			if r7 then
				r8 = 0.5
			else
				r8 = 0
			end
			r9 = r8
			if r5 then
				r8 = 0.5
			else
				r8 = 0
			end
			r10 = r8
			if (not r7) then
				r9 = (-0.5)
			end
			if (not r5) then
				r10 = (-0.5)
			end
			r5 = K[7]
			r7 = K[22]
			r8 = f2i(K[34])
			if K[19] then
				r6 = ((K[20] and tobit(-1) or 0))
			end
			r11 = f2i(K[31])
			if K[19] then
				r12 = bnot(r6)
				r6 = (((r12 ~= 0)) and 0.0 or 3.1415927410125732)
				r7 = r6
			end
			r6 = f2i(r7)
			if K[19] then
				r12 = (0.0 - r7)
				r7 = (r12 + (-0.0))
				r8 = f2i(r7)
			end
			if K[13] then
				r6 = r8
			end
			if K[19] then
				r11 = r6
			end
			r6 = r11
			r8 = i2f(r11)
			if (not K[18]) then
				if K[23] then
					r6 = 1061752795
				end
				r11 = i2f(r6)
				if K[23] then
					r7 = (((K[11] ~= 0)) and i2f(r6) or 2.356194496154785)
					r11 = r7
				end
				r7 = r11
				if K[23] then
					r6 = (0.0 - r11)
					r11 = (r6 + (-0.0))
					r5 = r11
				end
				if K[14] then
					r7 = r5
				end
				r8 = r7
				if (not K[16]) then
					r8 = K[28]
					if K[29] then
						r8 = K[6]
					end
				end
			end
			r7 = (0.0 - r8)
			r8 = (K[26] + r7)
			r7 = fma(0.5, 0, r9)
			r9 = fma(0.5, 1, r10)
			r10 = sin(r8)
			r5 = cos(r8)
			r8 = (K[12] * r9)
			r9 = (K[9] * r7)
			r7 = (K[32] * r10)
			r11 = (K[27] * r10)
			r10 = (K[32] * r5)
			r6 = (r8 * K[25])
			r12 = (K[8] * r5)
			r13 = (K[27] * r5)
			r5 = fma(K[10], r10, r11)
			r10 = (r8 * K[24])
			r11 = fma(r9, r12, r6)
			r12 = (r8 * K[21])
			r8 = (0.0 - r7)
			r7 = fma(K[10], r13, r8)
			r13 = fma(r9, r5, r10)
			r10 = (K[33] + r11)
			r11 = fma(r9, r7, r12)
			r12 = (K[17] + r13)
			r13 = (0.0 + r10)
			r10 = (K[15] + r11)
			r11 = (0.0 + r12)
			r12 = (r13 * W[11][1])
			r7 = (r13 * W[10][1])
			r9 = (r13 * W[9][1])
			r5 = (r13 * W[8][1])
			r13 = (0.0 + r10)
			r10 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[10][2], r7)
			r7 = fma(r11, W[9][2], r9)
			r9 = fma(r11, W[8][2], r5)
			r5 = fma(r13, W[11][3], r10)
			r10 = fma(r13, W[10][3], r12)
			r12 = fma(r13, W[9][3], r7)
			r7 = fma(r13, W[8][3], r9)
			r13 = (r5 + W[11][4])
			r5 = (r10 + W[10][4])
			r10 = (r12 + W[9][4])
			r12 = (r7 + W[8][4])
			r2 = r12
			r4 = r10
			r1 = r5
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

