-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_sign__wind_copy1.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r8)
			r8 = mn(0.0, r4)
			r4 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = (r8 + r2)
			r8 = (r4 > 0.0)
			r4 = (r6 > 0.0)
			r6 = D[10][3]
			if r11 then
				r2 = rsq(r5)
				r5 = r2
			else
				r5 = 0
			end
			r2 = r5
			if (not r11) then
				r2 = 0
			end
			K[16] = r2
			if r8 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if r4 then
				r12 = rsq(r10)
				r6 = r12
			end
			r12 = r6
			if r11 then
				r6 = (r2 * D[8][1])
				K[9] = r6
			else
				K[9] = 0
			end
			if r11 then
				r6 = (r2 * D[9][1])
				K[21] = r6
			else
				K[21] = 0
			end
			if r8 then
				r6 = (r9 * D[8][2])
				r10 = r6
			else
				r10 = 0
			end
			K[7] = r10
			if r8 then
				r10 = (r9 * D[9][2])
				r6 = r10
			else
				r6 = 0
			end
			K[17] = r6
			if r11 then
				r11 = (r2 * D[10][1])
				K[16] = r11
			end
			if r8 then
				r11 = (r9 * D[10][2])
				r5 = r11
			end
			K[13] = r5
			if (not r8) then
				K[13] = 0
			end
			if (not r8) then
				K[17] = 0
			end
			if (not r8) then
				K[7] = 0
			end
			if (not r4) then
				r12 = 0
			end
			K[19] = r12
			if r4 then
				r8 = (r12 * D[8][3])
				K[14] = r8
			else
				K[14] = 0
			end
			if r4 then
				r8 = (r12 * D[9][3])
				K[15] = r8
			else
				K[15] = 0
			end
			if r4 then
				r4 = (r12 * D[10][3])
				K[19] = r4
			end
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = (r3 + 0)
			r12 = fma(r4, 4.7142854557961842, 1)
			r8 = fma(r4, 0.4299283009344837, 1)
			r5 = fma(r4, 4.7142854557961842, 1)
			r4 = (r3 >= 0)
			r11 = (r4 and 1.0 or 0.0)
			r4 = (r3 + (-0.14000000059604645))
			r9 = (r3 >= 0.14000000059604645)
			r2 = (r9 and 1.0 or 0.0)
			r9 = A.ScaleAttr[2]
			r6 = fma(r11, (-1), 1)
			r10 = A.ScaleAttr[3]
			r13 = fma(r4, 0.25677814529377846, 1.060189962387085)
			r14 = fma(r11, (-1), 1)
			r15 = fma(r11, (-1), 1)
			r16 = (0.0 - r2)
			r17 = fma(r11, r16, r11)
			r11 = fma(r4, 3.055556084454818, 1.6599999666213989)
			r16 = A.ScaleAttr[4]
			r18 = (r3 >= 0.31999999284744263)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r4, 3.055556084454818, 1.6599999666213989)
			r4 = (r3 + (-0.31999999284744263))
			r20 = fma(r12, r17, r6)
			r6 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = fma(r8, r17, r14)
			r8 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = (0.0 - r19)
			r25 = fma(r2, r24, r2)
			r24 = fma(r5, r17, r15)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = (r1 + D[2][4])
			r1 = fma(r11, r25, r20)
			r20 = fma(r4, 1.2058822420847881, 2.2100000381469727)
			r11 = fma(r4, 0.21116172344023632, 1.106410026550293)
			r5 = fma(r4, 1.2058822420847881, 2.2100000381469727)
			r4 = (0.0 - r3)
			r15 = fma(r19, r4, r19)
			r4 = (r17 * r17)
			r19 = fma(r13, r25, r22)
			r13 = fma(r18, r25, r24)
			r18 = fma(r20, r15, r1)
			r20 = (r4 * 0)
			r4 = fma(r11, r15, r19)
			r19 = fma(r5, r15, r13)
			r15 = fma(r3, 3.0299999713897705, r18)
			r18 = (r20 * 0.5)
			r5 = (r18 * (-1))
			r18 = (r20 * 0.5)
			r13 = (r18 * 0)
			r18 = (r20 * 0.5)
			r20 = (r18 * 0)
			r18 = fma(r3, 1.25, r4)
			r4 = fma(r3, 3.0299999713897705, r19)
			r3 = (r7 * r15)
			r7 = fma(r17, r6, r20)
			r20 = fma(r17, r12, r5)
			r12 = (r18 * r9)
			r9 = fma(r17, r21, r13)
			K[12] = (r3 * D[3][2])
			r3 = fma(r7, r16, r8)
			r7 = (r4 * r10)
			K[20] = (r12 * D[3][3])
			r12 = fma(r20, r16, r14)
			r14 = (r3 * D[4][1])
			r20 = fma(r9, r16, r23)
			K[18] = (r7 * D[3][4])
			r7 = (r3 * D[5][1])
			r16 = fma(r12, D[4][2], r14)
			r14 = (r3 * D[6][1])
			r3 = fma(r12, D[5][2], r7)
			r7 = fma(r20, D[4][3], r16)
			r16 = fma(r12, D[6][2], r14)
			r14 = fma(r20, D[5][3], r3)
			K[11] = (r7 + D[4][4])
			r7 = fma(r20, D[6][3], r16)
			K[10] = (r14 + D[5][4])
			K[8] = (r7 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r8)
			r8 = (K[20] * r5)
			r5 = (r6 * K[9])
			r9 = (K[18] * r7)
			r7 = (r6 * K[21])
			r10 = fma(r8, K[7], r5)
			r5 = (r6 * K[16])
			r6 = fma(r8, K[17], r7)
			r7 = fma(r9, K[14], r10)
			r10 = fma(r8, K[13], r5)
			r5 = fma(r9, K[15], r6)
			r6 = (K[11] + r7)
			r7 = fma(r9, K[19], r10)
			r9 = (K[10] + r5)
			r5 = (r6 * W[11][1])
			r10 = (r6 * W[10][1])
			r8 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = (K[8] + r7)
			r7 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r11)
			r9 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r8)
			r6 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r4 = r5
			r2 = r7
			r1 = r9
			r3 = r6
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

