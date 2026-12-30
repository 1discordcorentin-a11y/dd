-- oink.industries
-- lua source: lua/zarev/vp/za0566/ew0566_deru__justone_copy1.lua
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r4 = sqrt(r6)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r5 = D[10][3]
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if (not r10) then
				r12 = 0
			end
			K[9] = r12
			if r11 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r2 = 0
			end
			K[12] = r2
			if r4 then
				r6 = rsq(r9)
				r5 = r6
			end
			r6 = r5
			if r10 then
				r5 = (r12 * D[8][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r10 then
				r5 = (r12 * D[9][1])
				K[14] = r5
			else
				K[14] = 0
			end
			if r11 then
				r5 = (r2 * D[8][2])
				r9 = r5
			else
				r9 = 0
			end
			K[20] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r5 = r9
			else
				r5 = 0
			end
			r9 = (r8 + r7)
			K[10] = r5
			if r10 then
				r10 = (r12 * D[10][1])
				K[9] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[12] = r10
			end
			if (not r11) then
				K[10] = 0
			end
			if (not r11) then
				K[20] = 0
			end
			if (not r4) then
				r6 = 0
			end
			K[19] = r6
			if r4 then
				r11 = (r6 * D[8][3])
				K[17] = r11
			else
				K[17] = 0
			end
			if r4 then
				r11 = (r6 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r4 then
				r4 = (r6 * D[10][3])
				K[19] = r4
			end
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = (r3 + 0)
			r6 = fma(r4, 1.6666669978035689, 0.77999997138977051)
			r11 = fma(r4, 1.6666669978035689, 0.77999997138977051)
			r10 = fma(r4, 1.6666669978035689, 0.77999997138977051)
			r4 = (r3 >= 0)
			r2 = (r4 and 1.0 or 0.0)
			r4 = (r3 >= 0.090000003576278687)
			r12 = (r4 and 1.0 or 0.0)
			r4 = A.ScaleAttr[3]
			r5 = A.ScaleAttr[2]
			r7 = (r3 + (-0.090000003576278687))
			r8 = fma(r2, (-0.77999997138977051), 0.77999997138977051)
			r13 = (0.0 - r12)
			r14 = fma(r2, r13, r2)
			r13 = (r3 >= 0.2800000011920929)
			r15 = (r13 and 1.0 or 0.0)
			r13 = fma(r2, (-0.77999997138977051), 0.77999997138977051)
			r16 = fma(r2, (-0.77999997138977051), 0.77999997138977051)
			r2 = fma(0.36842101960961471, r7, 0.93000000715255737)
			r17 = fma(0.36842101960961471, r7, 0.93000000715255737)
			r18 = fma(0.36842101960961471, r7, 0.93000000715255737)
			r7 = A.ScaleAttr[4]
			r19 = fma(r6, r14, r8)
			r8 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r21 = (0.0 - r15)
			r22 = fma(r12, r21, r12)
			r21 = fma(r11, r14, r13)
			r11 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r23 = (r3 + (-0.2800000011920929))
			r24 = (r1 + D[2][4])
			r1 = fma(r10, r14, r16)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r2, r22, r19)
			r19 = fma(r23, 0.069444378332039342, 1)
			r2 = fma(r23, 0.069444378332039342, 1)
			r14 = fma(r23, 0.069444378332039342, 1)
			r23 = (r24 * r24)
			r10 = (0.0 - r3)
			r25 = fma(r15, r10, r15)
			r10 = fma(r17, r22, r21)
			r17 = fma(r18, r22, r1)
			r18 = (r23 * 0)
			r23 = fma(r19, r25, r16)
			r19 = fma(r2, r25, r10)
			r2 = fma(r14, r25, r17)
			r17 = (r18 * 0.5)
			r14 = (r17 * (-1))
			r17 = (r18 * 0.5)
			r25 = (r17 * 0)
			r17 = fma(r3, 1.0499999523162842, r23)
			r23 = (r18 * 0.5)
			r18 = (r23 * 0)
			r23 = fma(r3, 1.0499999523162842, r19)
			r19 = (r9 * r17)
			r17 = fma(r24, r8, r18)
			r8 = fma(r3, 1.0499999523162842, r2)
			r3 = fma(r24, r6, r14)
			r6 = (r23 * r5)
			K[11] = (r19 * D[3][2])
			r19 = fma(r17, r7, r11)
			r17 = (r8 * r4)
			r8 = fma(r24, r20, r25)
			K[16] = (r6 * D[3][3])
			r6 = fma(r3, r7, r13)
			r3 = (r19 * D[4][1])
			r13 = (r19 * D[5][1])
			K[21] = (r17 * D[3][4])
			r17 = fma(r8, r7, r12)
			r7 = fma(r6, D[4][2], r3)
			r3 = (r19 * D[6][1])
			r19 = fma(r6, D[5][2], r13)
			r13 = fma(r17, D[4][3], r7)
			r7 = fma(r6, D[6][2], r3)
			r6 = fma(r17, D[5][3], r19)
			K[18] = (r13 + D[4][4])
			r13 = fma(r17, D[6][3], r7)
			K[15] = (r6 + D[5][4])
			K[8] = (r13 + D[6][4])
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 1, r6)
			r6 = (K[11] * r8)
			r8 = (K[16] * r5)
			r5 = (r6 * K[13])
			r9 = (K[21] * r7)
			r7 = (r6 * K[14])
			r10 = fma(r8, K[20], r5)
			r5 = (r6 * K[9])
			r6 = fma(r8, K[10], r7)
			r7 = fma(r9, K[17], r10)
			r10 = fma(r8, K[12], r5)
			r5 = fma(r9, K[7], r6)
			r6 = (K[18] + r7)
			r7 = fma(r9, K[19], r10)
			r10 = (K[15] + r5)
			r5 = (r6 * W[11][1])
			r9 = (r6 * W[10][1])
			r8 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = (K[8] + r7)
			r7 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r9)
			r9 = fma(r10, W[9][2], r8)
			r8 = fma(r10, W[8][2], r11)
			r10 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r8)
			r6 = (r10 + W[11][4])
			r10 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r9 + W[8][4])
			r2 = r5
			r4 = r7
			r1 = r10
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

