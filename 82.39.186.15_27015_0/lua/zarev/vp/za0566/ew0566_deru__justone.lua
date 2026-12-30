-- oink.industries
-- lua source: lua/zarev/vp/za0566/ew0566_deru__justone.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r4)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r7)
			r9 = (r6 > 0.0)
			r6 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r5)
			r5 = r6
			r12 = r2
			if r9 then
				r13 = rsq(r4)
				r4 = r13
			else
				r4 = 0
			end
			r13 = (r6 > 0.0)
			r6 = r4
			if r10 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = r7
			if (not r9) then
				r6 = 0
			end
			K[9] = r6
			if (not r9) then
				r5 = 0
			end
			r7 = (r11 + (-0.0))
			r11 = clamp(r7, 0.0, 1.0)
			K[8] = r5
			if (not r10) then
				r4 = 0
			end
			K[13] = r4
			if r13 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = (r11 + r2)
			r11 = r8
			if r9 then
				r8 = (r6 * D[8][1])
				K[8] = r8
			end
			if r9 then
				r8 = (r6 * D[9][1])
				r12 = r8
			end
			K[7] = r12
			if r10 then
				r12 = (r4 * D[8][2])
				r8 = r12
			else
				r8 = 0
			end
			K[17] = r8
			if r10 then
				r8 = (r4 * D[9][2])
				K[20] = r8
			else
				K[20] = 0
			end
			if r9 then
				r8 = (r6 * D[10][1])
				K[9] = r8
			end
			if r10 then
				r8 = (r4 * D[10][2])
				K[13] = r8
			end
			if (not r9) then
				K[7] = 0
			end
			if (not r10) then
				K[17] = 0
			end
			if (not r13) then
				r11 = 0
			end
			K[19] = r11
			if r13 then
				r10 = (r11 * D[8][3])
				K[14] = r10
			else
				K[14] = 0
			end
			if r13 then
				r10 = (r11 * D[9][3])
				K[15] = r10
			else
				K[15] = 0
			end
			if r13 then
				r13 = (r11 * D[10][3])
				K[19] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.ScaleAttr[2]
			r11 = (r3 + 0)
			r10 = (r3 >= 0.090000003576278687)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.090000003576278687))
			r8 = fma(r11, 1.6666669978035689, 0.77999997138977051)
			r4 = fma(r11, 1.6666669978035689, 0.77999997138977051)
			r6 = fma(r11, 1.6666669978035689, 0.77999997138977051)
			r11 = (r3 >= 0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = fma(r12, (-0.77999997138977051), 0.77999997138977051)
			r2 = fma(r12, (-0.77999997138977051), 0.77999997138977051)
			r7 = (0.0 - r9)
			r14 = fma(r12, r7, r12)
			r7 = fma(r12, (-0.77999997138977051), 0.77999997138977051)
			r12 = fma(r10, 0.36842101960961471, 0.93000000715255737)
			r15 = (r3 >= 0.2800000011920929)
			r16 = (r15 and 1.0 or 0.0)
			r15 = A.ScaleAttr[3]
			r17 = fma(r10, 0.36842101960961471, 0.93000000715255737)
			r18 = fma(r10, 0.36842101960961471, 0.93000000715255737)
			r10 = A.ScaleAttr[4]
			r19 = fma(r8, r14, r11)
			r8 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r21 = fma(r4, r14, r2)
			r2 = (r3 + (-0.2800000011920929))
			r4 = (0.0 - r16)
			r22 = fma(r9, r4, r9)
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = fma(r6, r14, r7)
			r14 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r4 = (r1 + D[2][4])
			r1 = fma(r2, 0.069444378332039342, 1)
			r23 = fma(r2, 0.069444378332039342, 1)
			r24 = fma(r2, 0.069444378332039342, 1)
			r2 = fma(r12, r22, r19)
			r19 = (0.0 - r3)
			r12 = fma(r16, r19, r16)
			r16 = (r4 * r4)
			r19 = fma(r18, r22, r9)
			r18 = fma(r17, r22, r21)
			r21 = fma(r1, r12, r2)
			r1 = (r16 * 0)
			r16 = fma(r24, r12, r19)
			r24 = fma(r23, r12, r18)
			r23 = fma(r3, 1.0499999523162842, r21)
			r21 = (r1 * 0.5)
			r12 = (r21 * (-1))
			r21 = (r1 * 0.5)
			r18 = (r21 * 0)
			r21 = (r1 * 0.5)
			r1 = (r21 * 0)
			r21 = fma(r3, 1.0499999523162842, r24)
			r24 = (r5 * r23)
			r23 = fma(r4, r8, r1)
			r1 = fma(r4, r11, r12)
			r11 = fma(r3, 1.0499999523162842, r16)
			r3 = (r21 * r13)
			K[11] = (r24 * D[3][2])
			r24 = fma(r23, r10, r14)
			r14 = fma(r4, r20, r18)
			r18 = (r11 * r15)
			K[16] = (r3 * D[3][3])
			r3 = fma(r1, r10, r6)
			r6 = (r24 * D[4][1])
			r1 = fma(r14, r10, r7)
			r10 = (r24 * D[5][1])
			K[21] = (r18 * D[3][4])
			r18 = fma(r3, D[4][2], r6)
			r6 = (r24 * D[6][1])
			r24 = fma(r3, D[5][2], r10)
			r10 = fma(r1, D[4][3], r18)
			r18 = fma(r3, D[6][2], r6)
			r3 = fma(r1, D[5][3], r24)
			K[18] = (r10 + D[4][4])
			r10 = fma(r1, D[6][3], r18)
			K[10] = (r3 + D[5][4])
			K[12] = (r10 + D[6][4])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r8)
			r8 = (K[16] * r5)
			r5 = (r6 * K[8])
			r9 = (r6 * K[7])
			r10 = (K[21] * r7)
			r7 = fma(r8, K[17], r5)
			r5 = (r6 * K[9])
			r6 = fma(r8, K[20], r9)
			r9 = fma(r10, K[14], r7)
			r7 = fma(r8, K[13], r5)
			r8 = fma(r10, K[15], r6)
			r6 = (K[18] + r9)
			r9 = fma(r10, K[19], r7)
			r10 = (K[10] + r8)
			r8 = (r6 * W[10][1])
			r7 = (r6 * W[11][1])
			r5 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = (K[12] + r9)
			r9 = fma(r10, W[10][2], r8)
			r8 = fma(r10, W[11][2], r7)
			r7 = fma(r10, W[9][2], r5)
			r5 = fma(r10, W[8][2], r11)
			r11 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[9][3], r7)
			r7 = fma(r6, W[8][3], r5)
			r6 = (r11 + W[10][4])
			r11 = (r9 + W[11][4])
			r9 = (r8 + W[9][4])
			r8 = (r7 + W[8][4])
			r2 = r8
			r4 = r9
			r1 = r6
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

