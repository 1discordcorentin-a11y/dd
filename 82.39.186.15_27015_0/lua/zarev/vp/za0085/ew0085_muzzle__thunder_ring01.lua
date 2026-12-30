-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_muzzle__thunder_ring01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[22] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[21] = r6
			else
				K[21] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[24] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[11] = r9
			else
				K[11] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[22] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[24] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r2 * 2.0)
			r10 = floor(r5)
			r5 = (r11 * 2.0)
			r12 = floor(r5)
			r5 = (r7 < 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = (r7 > 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = (r10 < 0.0)
			r6 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r13 = (r10 > 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.51999998092651367))
			r14 = fma(r5, 0.19230768789906458, 0.14000000059604645)
			r15 = fma(r5, 0.65384618470654798, 0.12999999523162842)
			r16 = fma(r13, 0.083333343681361527, 0.23999999463558197)
			r17 = fma(r13, (-0.1875), 0.4699999988079071)
			r18 = fma(r5, 0.19230768789906458, 0.14000000059604645)
			r5 = fma(r13, 0.083333343681361527, 0.23999999463558197)
			r13 = (r4 + r2)
			r19 = (r2 + r11)
			r20 = (r4 + r11)
			r21 = (r12 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r6)
			r6 = (r21 + r10)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = fma(r13, 0.5, (-0.5))
			r13 = fma(r19, 0.5, (-0.5))
			r19 = fma(r20, 0.5, (-0.5))
			r20 = (r1 * (-0.15200313166341733))
			r21 = (0.0 - r9)
			r9 = (r21 + r7)
			r7 = (0.0 - r22)
			r22 = (r7 + r12)
			r12 = (r10 * 0)
			r10 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r23 = (r3 >= 0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.51999998092651367)
			r25 = (r23 and 1.0 or 0.0)
			r23 = (r6 * 0)
			r6 = fma(r24, (-0.14000000059604645), 0.14000000059604645)
			r26 = fma(r24, (-0.12999999523162842), 0.12999999523162842)
			r27 = fma(r24, (-0.14000000059604645), 0.14000000059604645)
			r28 = (0.0 - r25)
			r29 = fma(r24, r28, r24)
			r28 = fma(r12, 2.0, 0)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = fma(r10, 2.0, 0)
			r10 = (r22 * 1)
			r22 = (r9 * 0)
			r9 = fma(r14, r29, r6)
			r6 = fma(r15, r29, r26)
			r15 = (0.0 - r3)
			r26 = fma(r25, r15, r25)
			r15 = fma(r18, r29, r27)
			r29 = A.ScaleAttr[3]
			r27 = (r19 * 0)
			r19 = (r28 * r23)
			r18 = exp2(r20)
			r20 = fma(r16, r26, r9)
			r9 = fma(r17, r26, r6)
			r17 = (r12 * r10)
			r6 = fma(r5, r26, r15)
			r26 = A.ScaleAttr[2]
			r15 = (r23 * r13)
			r23 = (r22 * r21)
			r5 = (r10 * r7)
			r10 = fma(r27, 2.0, 0)
			r27 = fma(r19, (-2.0), r28)
			r28 = fma(r17, (-2.0), r12)
			r12 = fma(r15, (-2.0), r13)
			r13 = fma(r23, (-2.0), r21)
			r23 = fma(r5, (-2.0), r7)
			r7 = (r10 * r22)
			r22 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = fma(r18, (-9.9999976158147774), 9.9999976158147774)
			r18 = fma(r7, (-2.0), r10)
			r10 = fma(r22, 6.2831854820251465, r12)
			r12 = fma(r4, 6.2831854820251465, r13)
			r13 = A.ScaleAttr[4]
			r4 = fma(r11, 6.2831854820251465, r23)
			r23 = fma(r3, 0.37999999523162842, r9)
			r9 = fma(r3, 0.2800000011920929, r20)
			r20 = fma(r3, 0.2800000011920929, r6)
			r3 = fma(r27, r2, r10)
			r27 = fma(r18, r2, r12)
			r18 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r6 = fma(r28, r2, r4)
			r28 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r11 = (r1 + D[2][4])
			r1 = (r23 * r26)
			r23 = (r8 * r9)
			r8 = sin(r27)
			K[14] = (r1 * D[3][3])
			r1 = cos(r3)
			r9 = cos(r27)
			r27 = sin(r3)
			r3 = cos(r6)
			r26 = (r20 * r29)
			r20 = sin(r6)
			K[8] = (r23 * D[3][2])
			r23 = (r11 * (-0.029146317580716615))
			r6 = exp2(r23)
			r23 = fma((-49.498363421199251), r6, 49.498363421199251)
			r6 = (0.0 - r23)
			r23 = (r11 + r6)
			r6 = (r23 * 50.000047683761295)
			r23 = (r6 * 0)
			r6 = (r23 * 0)
			r29 = (r23 * (-1))
			r22 = (r23 * 0)
			r23 = (r11 * (-0.029146317580716615))
			r11 = exp2(r23)
			r23 = fma(r11, (-50.000047683761295), 50.000047683761295)
			K[16] = (r26 * D[3][4])
			r26 = fma(r23, r18, r6)
			K[17] = (0.0 - r8)
			K[13] = (r9 * r3)
			K[15] = (r9 * r1)
			r18 = (r27 * r20)
			r6 = (r1 * r3)
			r11 = fma(r23, r12, r29)
			r12 = (r1 * r20)
			r1 = (r27 * r3)
			K[20] = fma(r8, r6, r18)
			K[7] = (r9 * r20)
			K[30] = (r9 * r27)
			r27 = fma(r23, r10, r22)
			r22 = (0.0 - r1)
			K[28] = fma(r8, r12, r22)
			r22 = fma(r26, r13, r28)
			r26 = (0.0 - r12)
			K[12] = fma(r8, r1, r26)
			r1 = fma(r11, r13, r2)
			r11 = fma(r27, r13, r4)
			K[10] = fma(r8, r18, r6)
			r6 = (r22 * D[4][1])
			r8 = (r22 * D[6][1])
			r18 = (r22 * D[5][1])
			r22 = fma(r1, D[4][2], r6)
			r6 = fma(r1, D[5][2], r18)
			r18 = fma(r11, D[4][3], r22)
			r22 = fma(r1, D[6][2], r8)
			r1 = fma(r11, D[5][3], r6)
			K[26] = (r18 + D[4][4])
			r18 = fma(r11, D[6][3], r22)
			K[19] = (r1 + D[5][4])
			K[18] = (r18 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[14] * r8)
			r8 = (K[8] * r6)
			r6 = (r5 * K[17])
			r9 = (K[16] * r7)
			r7 = fma(r8, K[13], r6)
			r6 = (r5 * K[15])
			r10 = fma(r8, K[20], r6)
			r6 = fma(K[7], r9, r7)
			r7 = (r5 * K[30])
			r11 = fma(K[28], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[12], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[10], r9, r5)
			r5 = fma(r7, K[23], r11)
			r11 = (r10 * K[21])
			r8 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = (r10 * K[27])
			r10 = fma(r7, K[25], r11)
			r11 = fma(r9, K[24], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r7, K[22], r6)
			r6 = fma(r9, K[11], r10)
			r10 = fma(K[26], r5, r11)
			r11 = fma(r9, K[9], r8)
			r8 = fma(K[19], r5, r6)
			r6 = (r10 * W[0][1])
			r9 = (r10 * W[1][1])
			r7 = fma(K[18], r5, r11)
			r5 = (r10 * W[2][1])
			r11 = (r10 * W[9][1])
			r12 = fma(r8, W[0][2], r6)
			r6 = fma(r8, W[1][2], r9)
			r9 = (r10 * W[3][1])
			r13 = fma(r8, W[2][2], r5)
			r5 = fma(r8, W[9][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r6)
			r6 = fma(r8, W[3][2], r9)
			r9 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[9][3], r5)
			r5 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r7, W[3][3], r6)
			r6 = (r9 + W[2][4])
			r9 = (r13 + W[9][4])
			r13 = (r5 * W[7][1])
			r14 = (r5 * W[6][1])
			r5 = (r12 + W[3][4])
			r12 = (r6 + 0.075000002980232239)
			r6 = fma(r11, W[7][2], r13)
			r13 = fma(r11, W[6][2], r14)
			r11 = (r10 * W[11][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r12, W[7][3], r6)
			r6 = fma(r12, W[6][3], r13)
			r12 = fma(r8, W[11][2], r11)
			r11 = fma(r8, W[8][2], r14)
			r8 = fma(r5, W[7][4], r10)
			r10 = fma(r5, W[6][4], r6)
			r5 = (1.0 / r8)
			r8 = fma(r7, W[11][3], r12)
			r12 = fma(r7, W[8][3], r11)
			r7 = (r8 + W[11][4])
			r8 = (r12 + W[8][4])
			r12 = (r10 * r5)
			r10 = (r12 * r7)
			r4 = r8
			r3 = r9
			r1 = r10
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

