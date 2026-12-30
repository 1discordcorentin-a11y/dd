-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_bullet__omote_burst.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r9)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = r5
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = mn(0.0, r4)
			r13 = r7
			if r11 then
				r7 = rsq(r8)
				r8 = r7
			else
				r8 = 0
			end
			r7 = r8
			if (not r10) then
				r13 = 0
			end
			K[19] = r13
			if r6 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[8][1])
				r16 = r15
			else
				r16 = 0
			end
			K[16] = r16
			if r10 then
				r16 = (r13 * D[9][1])
				K[24] = r16
			else
				K[24] = 0
			end
			if r11 then
				r16 = (r8 * D[8][2])
				r15 = r16
			else
				r15 = 0
			end
			K[15] = r15
			if r11 then
				r15 = (r8 * D[9][2])
				r16 = r15
			else
				r16 = 0
			end
			K[30] = r16
			if r10 then
				r16 = (r13 * D[10][1])
				K[19] = r16
			end
			r16 = (r12 + r5)
			if r11 then
				r12 = (r8 * D[10][2])
				r7 = r12
			end
			K[22] = r7
			if (not r10) then
				K[16] = 0
			end
			if (not r11) then
				K[22] = 0
			end
			if (not r11) then
				K[30] = 0
			end
			if (not r11) then
				K[15] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r2 = r11
			end
			K[21] = r2
			if r6 then
				r2 = (r9 * D[9][3])
				r11 = r2
			else
				r11 = 0
			end
			K[13] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[28] = r14
			if (not r6) then
				K[28] = 0
			end
			if (not r6) then
				K[13] = 0
			end
			if (not r6) then
				K[21] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r11 = (r4 + r6)
			r9 = (r6 + r14)
			r2 = (r4 + r14)
			r10 = fma(r11, 0.5, (-0.5))
			r11 = fma(r9, 0.5, (-0.5))
			r9 = fma(r2, 0.5, (-0.5))
			r2 = (r4 * 2.0)
			r7 = floor(r2)
			r2 = (r7 < 0.0)
			r12 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r8 = (r7 > 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (r6 * 2.0)
			r5 = (0.0 - r12)
			r12 = (r5 + r7)
			r7 = floor(r8)
			r8 = (r14 * 2.0)
			r5 = (r3 + (-0.15000000596046448))
			r13 = floor(r8)
			r8 = (r3 + (-0.070000000298023224))
			r15 = fma(r2, 3.2857141184563545, 0.28999999165534973)
			r17 = fma(r2, 3.2857141184563545, 0.28999999165534973)
			r18 = fma(r2, 3.2857141184563545, 0.28999999165534973)
			r2 = (r3 + (-0.40999999642372131))
			r19 = (r3 + (-0.68999999761581421))
			r20 = fma(1.1363336985773365, r5, 0.68484997749328613)
			r21 = fma(1.1363336985773365, r5, 0.68484997749328613)
			r22 = fma(1.1363336985773365, r5, 0.68484997749328613)
			r5 = fma(2.0606248112325689, r8, 0.51999998092651367)
			r23 = fma(2.0606248112325689, r8, 0.51999998092651367)
			r24 = fma(2.0606248112325689, r8, 0.51999998092651367)
			r8 = fma(0.19478563668563689, r2, 0.89091002941131592)
			r25 = (r3 + (-0.27000001072883606))
			r26 = fma(0.17596771504826919, r19, 0.94545000791549683)
			r27 = fma(0.19478563668563689, r2, 0.89091002941131592)
			r28 = fma(0.19478563668563689, r2, 0.89091002941131592)
			r2 = fma(0.17596771504826919, r19, 0.94545000791549683)
			r29 = (r7 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(0.17596771504826919, r19, 0.94545000791549683)
			r19 = (r7 > 0.0)
			r7 = (r19 and 1.0 or 0.0)
			r19 = fma(0.49785721280137601, r25, 0.82121002674102783)
			r31 = (r13 < 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(0.49785721280137601, r25, 0.82121002674102783)
			r33 = fma(0.49785721280137601, r25, 0.82121002674102783)
			r25 = (r13 > 0.0)
			r13 = (r25 and 1.0 or 0.0)
			r25 = (r3 >= 0)
			r34 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r30)
			r30 = (r25 + r7)
			r25 = (r3 >= 0.070000000298023224)
			r7 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r32)
			r32 = (r25 + r13)
			r13 = fma(r34, (-0.28999999165534973), 0.28999999165534973)
			r25 = (r10 * 0)
			r10 = fma(r34, (-0.28999999165534973), 0.28999999165534973)
			r35 = fma(r34, (-0.28999999165534973), 0.28999999165534973)
			r36 = (0.0 - r7)
			r37 = fma(r34, r36, r34)
			r34 = (r11 * 0)
			r11 = (r9 * 0)
			r9 = fma(r25, 2.0, 0)
			r25 = fma(r34, 2.0, 0)
			r34 = fma(r11, 2.0, 0)
			r11 = fma(r15, r37, r13)
			r15 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r38 = (r3 >= 0.15000000596046448)
			r39 = (r38 and 1.0 or 0.0)
			r38 = fma(r17, r37, r10)
			r17 = (r30 * 0)
			r30 = fma(r18, r37, r35)
			r35 = (0.0 - r39)
			r18 = fma(r7, r35, r7)
			r35 = (r3 >= 0.27000001072883606)
			r7 = (r35 and 1.0 or 0.0)
			r35 = (r3 >= 0.40999999642372131)
			r37 = (r35 and 1.0 or 0.0)
			r35 = fma(r23, r18, r38)
			r23 = (0.0 - r7)
			r38 = fma(r39, r23, r39)
			r39 = (r12 * 1)
			r12 = (r32 * 0)
			r32 = fma(r5, r18, r11)
			r11 = fma(r24, r18, r30)
			r24 = A.ScaleAttr[4]
			r30 = (r9 * r17)
			r18 = fma(r21, r38, r35)
			r35 = (r25 * r12)
			r21 = (0.0 - r37)
			r5 = fma(r7, r21, r7)
			r21 = fma(r20, r38, r32)
			r32 = fma(r22, r38, r11)
			r38 = fma(r30, (-2.0), r9)
			r30 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r22 = fma(r35, (-2.0), r25)
			r25 = A.LocalPosAttr[1]
			r35 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r7 = (r17 * r15)
			r17 = (r1 + D[2][4])
			r23 = (r34 * r39)
			r10 = (r39 * r36)
			r39 = (r12 * r13)
			r12 = fma(r31, r5, r18)
			r18 = fma(r7, (-2.0), r15)
			r7 = (r17 * r17)
			r15 = fma(r23, (-2.0), r34)
			r34 = (r3 >= 0.68999999761581421)
			r23 = (r34 and 1.0 or 0.0)
			r34 = fma(r10, (-2.0), r36)
			r36 = fma(r19, r5, r21)
			r21 = fma(r33, r5, r32)
			r5 = (r7 * 0)
			r7 = fma(r39, (-2.0), r13)
			r13 = (0.0 - r23)
			r39 = fma(r37, r13, r37)
			r37 = (r4 + (-0.5))
			r4 = (r14 + (-0.5))
			r14 = (r6 + (-0.5))
			r6 = (r5 * 0.5)
			r13 = (r6 * (-1))
			r6 = (r5 * 0.5)
			r32 = (r6 * 0)
			r6 = (r5 * 0.5)
			r5 = (r6 * 0)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = fma(r27, r39, r36)
			r27 = fma(r8, r39, r12)
			r8 = fma(r28, r39, r21)
			r28 = A.ScaleAttr[2]
			r21 = fma(r4, 0, r34)
			r4 = fma(r37, 0, r18)
			r37 = A.ScaleAttr[3]
			r18 = fma(r14, 6.2831854820251465, r7)
			r14 = (0.0 - r3)
			r7 = fma(r23, r14, r23)
			r14 = fma(r17, r30, r5)
			r5 = fma(r15, r1, r21)
			r21 = fma(r17, r9, r13)
			r13 = fma(r38, r1, r4)
			r38 = fma(r22, r1, r18)
			r1 = fma(r26, r7, r6)
			r26 = fma(r2, r7, r27)
			r2 = fma(r29, r7, r8)
			r29 = fma(r21, r24, r35)
			r35 = fma(r17, r11, r32)
			r11 = cos(r13)
			r32 = fma(r3, 1, r1)
			r1 = sin(r5)
			r17 = cos(r5)
			r5 = fma(r3, 1, r26)
			r26 = sin(r38)
			r21 = fma(r14, r24, r25)
			r25 = cos(r38)
			r38 = fma(r35, r24, r20)
			r20 = fma(r3, 1, r2)
			K[11] = sin(r13)
			r13 = (r16 * r32)
			r16 = (r5 * r28)
			r5 = (r21 * D[6][1])
			r28 = (r21 * D[4][1])
			r32 = (r21 * D[5][1])
			r21 = (r20 * r37)
			K[20] = (r11 * r17)
			K[18] = (r16 * D[3][3])
			r16 = (r26 * r1)
			r37 = (r17 * r26)
			K[23] = (r11 * r26)
			r26 = (r25 * r1)
			r20 = (r17 * r25)
			r17 = fma(r29, D[6][2], r5)
			K[27] = (r11 * r25)
			K[29] = (r11 * r1)
			K[25] = (r13 * D[3][2])
			r13 = (0.0 - r26)
			K[7] = fma(K[11], r37, r13)
			r13 = fma(r29, D[4][2], r28)
			r28 = fma(r29, D[5][2], r32)
			r32 = fma(r38, D[6][3], r17)
			K[9] = (r21 * D[3][4])
			K[8] = fma(K[11], r16, r20)
			r21 = fma(r38, D[5][3], r28)
			K[14] = fma(K[11], r20, r16)
			r20 = (0.0 - r37)
			K[17] = fma(K[11], r26, r20)
			r26 = fma(r38, D[4][3], r13)
			K[10] = (r26 + D[4][4])
			K[12] = (r21 + D[5][4])
			K[26] = (r32 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[18] * r5)
			r5 = (K[25] * r8)
			r8 = (K[7] * r6)
			r9 = (K[9] * r7)
			r7 = (r6 * K[20])
			r10 = fma(K[8], r5, r8)
			r8 = (K[14] * r6)
			r11 = fma(r5, K[29], r7)
			r7 = fma(K[23], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(K[17], r5, r8)
			r8 = (0.0 - r9)
			r12 = fma(K[11], r8, r11)
			r8 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r5 = fma(K[27], r9, r6)
			r6 = (0.0 + r12)
			r12 = (r8 * K[16])
			r10 = (r8 * K[24])
			r11 = fma(0.0, r9, r7)
			r7 = (0.0 + r5)
			r5 = fma(r6, K[15], r12)
			r12 = (r8 * K[19])
			r8 = fma(r6, K[30], r10)
			r10 = (r11 + 1.0)
			r11 = fma(r7, K[21], r5)
			r5 = fma(r6, K[22], r12)
			r6 = fma(r7, K[13], r8)
			r8 = fma(K[10], r10, r11)
			r11 = fma(r7, K[28], r5)
			r5 = fma(K[12], r10, r6)
			r6 = (r8 * W[11][1])
			r7 = (r8 * W[9][1])
			r12 = (r8 * W[10][1])
			r9 = (r8 * W[8][1])
			r8 = fma(K[26], r10, r11)
			r11 = fma(r5, W[11][2], r6)
			r6 = fma(r5, W[9][2], r7)
			r7 = fma(r5, W[10][2], r12)
			r12 = fma(r5, W[8][2], r9)
			r5 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[8][3], r12)
			r8 = (r5 + W[11][4])
			r5 = (r11 + W[9][4])
			r11 = (r6 + W[10][4])
			r6 = (r7 + W[8][4])
			r2 = r6
			r3 = r5
			r1 = r11
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

