-- oink.industries
-- lua source: lua/zarev/vp/za0555/ew0555_voice__main_out.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			K[21] = r12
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
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[30] = r6
			else
				K[30] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[21] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = (r4 * 2.0)
			r11 = A.RandomAttr[2]
			r5 = floor(r2)
			r2 = A.RandomAttr[3]
			r7 = (r5 < 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r12 = (r5 > 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r10)
			r10 = (r12 + r5)
			r5 = fma(r7, 1.2500002793967682, 0.95999997854232788)
			r12 = fma(r7, 1.2500002793967682, 0.95999997854232788)
			r9 = fma(r7, 1.2500002793967682, 0.95999997854232788)
			r7 = (r3 + (-0.40999999642372131))
			r6 = (r3 >= 0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = (r11 * 2.0)
			r14 = (r3 >= 0.20000000298023224)
			r15 = (r14 and 1.0 or 0.0)
			r14 = floor(r6)
			r6 = (r2 * 2.0)
			r16 = fma(r7, 0.66666658388243083, 1.3799999952316284)
			r17 = floor(r6)
			r6 = fma(r7, 0.66666658388243083, 1.3799999952316284)
			r18 = fma(r7, 0.66666658388243083, 1.3799999952316284)
			r7 = fma(r13, (-0.95999997854232788), 0.95999997854232788)
			r19 = fma(r13, (-0.95999997854232788), 0.95999997854232788)
			r20 = fma(r13, (-0.95999997854232788), 0.95999997854232788)
			r21 = (r3 + (-0.64999997615814209))
			r22 = (0.0 - r15)
			r23 = fma(r13, r22, r13)
			r13 = (r3 + (-0.20000000298023224))
			r22 = (r4 + r11)
			r24 = fma(r21, 0.20000013623917878, 1.5399999618530273)
			r25 = fma(r21, 0.20000013623917878, 1.5399999618530273)
			r26 = fma(r21, 0.20000013623917878, 1.5399999618530273)
			r21 = fma(r5, r23, r7)
			r5 = (r11 + r2)
			r7 = (r4 + r2)
			r27 = fma(0.80952363043955378, r13, 1.2100000381469727)
			r28 = fma(0.80952363043955378, r13, 1.2100000381469727)
			r29 = fma(0.80952363043955378, r13, 1.2100000381469727)
			r13 = (r14 < 0.0)
			r30 = (r13 and 1.0 or 0.0)
			r13 = fma(r12, r23, r19)
			r19 = (r14 > 0.0)
			r14 = (r19 and 1.0 or 0.0)
			r19 = fma(r22, 0.5, (-0.5))
			r22 = (r17 < 0.0)
			r12 = (r22 and 1.0 or 0.0)
			r22 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = (r17 > 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r30)
			r30 = (r7 + r14)
			r14 = (r3 >= 0.40999999642372131)
			r7 = (r14 and 1.0 or 0.0)
			r14 = (r19 * 0)
			r19 = (r22 * 0)
			r22 = (r5 * 0)
			r5 = (0.0 - r12)
			r12 = (r5 + r17)
			r5 = (0.0 - r7)
			r17 = fma(r15, r5, r15)
			r15 = fma(r9, r23, r20)
			r20 = fma(r14, 2.0, 0)
			r14 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r5 = fma(r19, 2.0, 0)
			r19 = (r3 >= 0.64999997615814209)
			r31 = (r19 and 1.0 or 0.0)
			r19 = fma(r22, 2.0, 0)
			r22 = fma(r27, r17, r21)
			r21 = fma(r28, r17, r13)
			r13 = fma(r29, r17, r15)
			r29 = (r30 * 0)
			r30 = (0.0 - r31)
			r15 = fma(r7, r30, r7)
			r7 = (r10 * 0)
			r10 = (r12 * 0)
			r12 = fma(r16, r15, r22)
			r22 = fma(r6, r15, r21)
			r6 = fma(r18, r15, r13)
			r15 = (r20 * r29)
			r13 = (r19 * r7)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = (r5 * r10)
			r21 = fma(r15, (-2.0), r20)
			r20 = A.ScaleAttr[3]
			r15 = (r29 * r14)
			r29 = (r7 * r9)
			r7 = (r10 * r23)
			r10 = (0.0 - r3)
			r16 = fma(r31, r10, r31)
			r10 = fma(r13, (-2.0), r19)
			r13 = (r2 + (-0.5))
			r2 = fma(r15, (-2.0), r14)
			r14 = fma(r29, (-2.0), r9)
			r9 = (r4 + (-0.5))
			r4 = fma(r7, (-2.0), r23)
			r23 = (r11 + (-0.5))
			r11 = fma(r26, r16, r6)
			r26 = fma(r18, (-2.0), r5)
			r5 = A.ScaleAttr[2]
			r18 = fma(r24, r16, r12)
			r24 = fma(r13, 0, r14)
			r13 = fma(r25, r16, r22)
			r16 = A.ScaleAttr[4]
			r22 = fma(r9, 0, r2)
			r2 = fma(r23, 6.2831854820251465, r4)
			r4 = fma(r3, 1.6100000143051147, r11)
			r11 = fma(r10, r1, r24)
			r10 = fma(r3, 1.6100000143051147, r18)
			r18 = fma(r21, r1, r22)
			r21 = fma(r3, 1.6100000143051147, r13)
			r3 = fma(r26, r1, r2)
			r26 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r22 = (r4 * r20)
			r4 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r23 = (r1 + D[2][4])
			r1 = (r8 * r10)
			K[17] = sin(r11)
			K[9] = (r22 * D[3][4])
			r22 = cos(r11)
			r11 = cos(r18)
			r10 = (r21 * r5)
			r5 = sin(r18)
			r18 = cos(r3)
			r21 = sin(r3)
			K[16] = (r1 * D[3][2])
			r1 = ((-0.4941091138712787) * r23)
			r3 = exp2(r1)
			r1 = fma((-2.9197903448828897), r3, 2.9197903448828897)
			r3 = (0.0 - r1)
			r1 = (r3 + r23)
			r3 = (r1 * 3.4482756069242506)
			r1 = (r3 * 0)
			r3 = (r1 * 0)
			r8 = (r1 * 0)
			r9 = (r1 * 1)
			r1 = ((-0.4941091138712787) * r23)
			r23 = exp2(r1)
			r1 = fma(r23, (-3.4482756069242506), 3.4482756069242506)
			r23 = fma(r1, r26, r3)
			K[7] = (r10 * D[3][3])
			r10 = (r11 * r18)
			K[25] = (r22 * r11)
			r3 = (r5 * r21)
			K[27] = (r22 * r18)
			r26 = fma(r1, r2, r8)
			r2 = (r5 * r18)
			K[13] = fma(K[17], r10, r3)
			r18 = (r11 * r21)
			r11 = (r22 * r21)
			K[14] = (r22 * r5)
			r22 = fma(r1, r13, r9)
			r13 = (0.0 - r2)
			r1 = fma(K[17], r18, r13)
			r13 = fma(r23, r16, r4)
			K[15] = (0.0 - r11)
			r11 = (0.0 - r18)
			K[18] = fma(K[17], r2, r11)
			r11 = fma(r26, r16, r20)
			K[28] = (0.0 - r1)
			r1 = fma(K[17], r3, r10)
			r3 = (r13 * D[4][1])
			r10 = (r13 * D[6][1])
			r20 = (r13 * D[5][1])
			r13 = fma(r22, r16, r24)
			K[26] = (0.0 - r1)
			r1 = fma(r11, D[4][2], r3)
			r3 = fma(r11, D[5][2], r20)
			r20 = fma(r13, D[4][3], r1)
			r1 = fma(r11, D[6][2], r10)
			r11 = fma(r13, D[5][3], r3)
			K[19] = (r20 + D[4][4])
			K[22] = (r11 + D[5][4])
			r11 = fma(r13, D[6][3], r1)
			K[24] = (r11 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = (K[9] * r7)
			r7 = fma(0.5, 0, r6)
			r6 = (K[16] * r8)
			r8 = (0.0 - r5)
			r9 = (K[17] * r8)
			r8 = (r5 * K[25])
			r10 = (K[7] * r7)
			r7 = fma(K[27], r6, r9)
			r9 = fma(r6, K[13], r8)
			r8 = fma(r10, K[15], r7)
			r7 = (r5 * K[14])
			r11 = fma(r10, K[28], r9)
			r9 = (0.0 + r8)
			r8 = (0.0 * r5)
			r5 = fma(r6, K[18], r7)
			r7 = (0.0 + r11)
			r11 = (r9 * K[29])
			r12 = fma(0.0, r6, r8)
			r6 = fma(r10, K[26], r5)
			r5 = (r9 * K[8])
			r8 = fma(r7, K[23], r11)
			r11 = (0.0 - r10)
			r10 = fma(0.0, r11, r12)
			r11 = (0.0 + r6)
			r6 = fma(r7, K[30], r5)
			r5 = (r10 + 1.0)
			r10 = fma(r11, K[20], r8)
			r8 = (r9 * K[21])
			r9 = fma(r11, K[12], r6)
			r6 = fma(K[19], r5, r10)
			r10 = fma(r7, K[11], r8)
			r7 = fma(K[22], r5, r9)
			r9 = (r6 * W[11][1])
			r8 = (r6 * W[10][1])
			r12 = (r6 * W[9][1])
			r13 = fma(r11, K[10], r10)
			r10 = (r6 * W[8][1])
			r6 = fma(r7, W[11][2], r9)
			r9 = fma(r7, W[10][2], r8)
			r8 = fma(r7, W[9][2], r12)
			r12 = fma(K[24], r5, r13)
			r5 = fma(r7, W[8][2], r10)
			r7 = fma(r12, W[11][3], r6)
			r6 = fma(r12, W[10][3], r9)
			r9 = fma(r12, W[9][3], r8)
			r8 = fma(r12, W[8][3], r5)
			r5 = (r7 + W[11][4])
			r7 = (r6 + W[10][4])
			r6 = (r9 + W[9][4])
			r9 = (r8 + W[8][4])
			r3 = r9
			r4 = r6
			r1 = r7
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

