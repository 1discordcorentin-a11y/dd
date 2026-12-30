-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_impact__toge.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			r2 = A.RandomAttr[1]
			r1 = A.ScaleAttr[1]
			r4 = mn(0.0, r2)
			r2 = (r4 + (-0.0))
			r4 = clamp(r2, 0.0, 1.0)
			r2 = (r4 + r1)
			r4 = (1.0 / r3)
			r3 = (K[5] * r4)
			K[23] = A.LocalVecAttr[1]
			K[14] = A.LocalVecAttr[2]
			K[37] = A.LocalVecAttr[3]
			r4 = (K[5] + D[2][4])
			K[21] = A.EmtMat2Attr[1]
			K[12] = A.EmtMat2Attr[2]
			K[36] = A.EmtMat2Attr[3]
			r1 = (K[5] < 0.0010000000474974513)
			K[32] = A.EmtMat0Attr[1]
			K[17] = A.EmtMat0Attr[2]
			K[13] = A.EmtMat0Attr[3]
			K[8] = A.EmtMat1Attr[1]
			K[26] = A.EmtMat1Attr[2]
			K[9] = A.EmtMat1Attr[3]
			r5 = ((-1/0) * r4)
			r6 = exp2(r5)
			r5 = fma((-0), r6, 0)
			r6 = (0.0 - r5)
			r5 = (r6 + r4)
			r6 = (r5 * 1)
			r5 = (r6 * 0)
			r6 = (r5 * 0)
			r7 = (r5 * 0)
			r8 = (r5 * 0)
			r5 = ((-1/0) * r4)
			r4 = exp2(r5)
			r5 = fma(r4, (-1), 1)
			r4 = fma(r5, K[23], r6)
			r6 = fma(r5, K[14], r7)
			r7 = fma(r5, K[37], r8)
			r8 = (K[5] * (-1/0))
			r5 = exp2(r8)
			r8 = fma((-0), r5, 0)
			r5 = (0.0 - r8)
			r8 = (K[5] + r5)
			r5 = (r8 * 1)
			r8 = (r5 * 0)
			r5 = (r8 * 0)
			r9 = (r8 * 0)
			r10 = (r8 * 0)
			r8 = (K[5] * (-1/0))
			r11 = exp2(r8)
			r8 = fma(r11, (-1), 1)
			r11 = fma(r8, K[23], r5)
			r5 = fma(r8, K[14], r9)
			r9 = fma(r8, K[37], r10)
			K[34] = r11
			K[22] = r5
			K[16] = r9
			if r1 then
				r1 = (K[23] * K[23])
				r9 = fma(K[14], K[14], r1)
				r1 = fma(K[37], K[37], r9)
				r9 = rsq(r1)
				r1 = (r9 * K[14])
				r5 = (r9 * K[23])
				r11 = (r9 * K[37])
				r9 = fma(r1, (-0.0010000000474974513), r6)
				r1 = fma(r5, (-0.0010000000474974513), r4)
				r5 = fma(r11, (-0.0010000000474974513), r7)
				K[34] = r1
				K[22] = r9
				K[16] = r5
			end
			r5 = (0.0 - K[34])
			r9 = (r4 + r5)
			r5 = (0.0 - K[22])
			r1 = (r6 + r5)
			r5 = (0.0 - K[16])
			r11 = (r7 + r5)
			r5 = (r9 * K[32])
			r8 = (r9 * K[8])
			r10 = fma(r1, K[17], r5)
			r5 = (r9 * K[21])
			r9 = fma(r1, K[26], r8)
			r8 = fma(r11, K[13], r10)
			r10 = fma(r1, K[12], r5)
			r5 = fma(r11, K[9], r9)
			r9 = (0.0 + r8)
			r8 = fma(r11, K[36], r10)
			r11 = (0.0 + r5)
			r5 = (r9 * r9)
			r10 = (0.0 + r8)
			r8 = fma(r11, r11, r5)
			r5 = fma(r10, r10, r8)
			r8 = sqrt(r5)
			r5 = (r8 < 0.0010000000474974513)
			K[33] = r9
			K[31] = r11
			K[20] = r10
			if r5 then
				r5 = (r4 * K[21])
				r10 = (r4 * K[8])
				r11 = (r4 * K[32])
				r9 = fma(r6, K[12], r5)
				r5 = fma(r6, K[26], r10)
				r10 = fma(r6, K[17], r11)
				r11 = fma(r7, K[36], r9)
				r9 = fma(r7, K[9], r5)
				r5 = fma(r7, K[13], r10)
				r10 = (0.0 + r11)
				r11 = (0.0 + r9)
				r9 = (0.0 + r5)
				K[33] = r9
				K[31] = r11
				K[20] = r10
			end
			r10 = (K[33] * K[33])
			r11 = (r3 >= 0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = fma(K[31], K[31], r10)
			r10 = (r3 >= 0.37999999523162842)
			r5 = (r10 and 1.0 or 0.0)
			r10 = fma(K[20], K[20], r11)
			r11 = rsq(r10)
			r10 = (r3 + 0)
			r8 = fma(r9, (-1), 1)
			r1 = fma(r9, (-1), 1)
			r12 = (0.0 - r5)
			r13 = fma(r9, r12, r9)
			r9 = (r3 >= 1)
			r12 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.37999999523162842))
			r3 = A.ScaleAttr[2]
			r14 = fma((-0.21052627451201836), r10, 1)
			r15 = fma((-0.86842101960961471), r10, 1)
			r10 = (0.0 - r12)
			r16 = fma(r5, r10, r5)
			K[11] = (r11 * K[31])
			K[10] = (r11 * K[20])
			r5 = fma(r14, r13, r1)
			r14 = fma((-0.20967741005130422), r9, 0.92000001668930054)
			r1 = fma((-0.16129035979478312), r9, 0.67000001668930054)
			r9 = fma(r15, r13, r8)
			r13 = (0.0 - W[16][3])
			r8 = (K[11] * r13)
			K[35] = (r11 * K[33])
			r11 = (0.0 - W[16][1])
			r13 = (K[10] * r11)
			r11 = fma(r14, r16, r5)
			r5 = fma(r1, r16, r9)
			r9 = (0.0 - W[16][2])
			r16 = (0.0 - r8)
			r8 = fma(K[10], r9, r16)
			r9 = (0.0 - W[16][2])
			r16 = (K[35] * r9)
			r9 = (0.0 - W[16][3])
			r1 = (0.0 - r13)
			r13 = fma(K[35], r9, r1)
			r1 = fma(r12, 0.79000002145767212, r11)
			r11 = fma(r12, 0.56999999284744263, r5)
			r5 = (r8 * r8)
			r12 = (0.0 - W[16][1])
			r9 = (0.0 - r16)
			r16 = fma(K[11], r12, r9)
			r12 = (r1 * r3)
			r3 = A.ScaleAttr[4]
			r1 = (r2 * r11)
			r11 = fma(r13, r13, r5)
			K[15] = (r1 * D[3][2])
			r1 = fma(r16, r16, r11)
			K[24] = (r12 * D[3][3])
			r12 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r2 = rsq(r1)
			r1 = A.EmtMat2Attr[4]
			K[27] = (r8 * r2)
			K[28] = (r13 * r2)
			K[25] = (r16 * r2)
			r2 = fma(r4, r3, r12)
			r12 = A.EmtMat0Attr[4]
			r4 = fma(r6, r3, r11)
			r11 = A.EmtMat1Attr[4]
			r6 = fma(r7, r3, r5)
			r5 = (r2 * K[21])
			r3 = (r2 * K[32])
			r7 = (r2 * K[8])
			r2 = fma(r4, K[12], r5)
			r5 = fma(r4, K[17], r3)
			r3 = fma(r4, K[26], r7)
			r4 = fma(r6, K[36], r2)
			K[18] = fma(r6, K[13], r5)
			r5 = fma(r6, K[9], r3)
			K[19] = (r4 + r1)
			K[30] = (K[18] + r12)
			K[29] = (r5 + r11)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0.69999998807907104, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[15] * r9)
			r9 = (K[24] * r5)
			r5 = (K[35] * r9)
			r7 = (K[11] * r9)
			r6 = (K[10] * r9)
			r9 = fma(r8, K[27], r5)
			r5 = fma(r8, K[28], r7)
			r7 = fma(r8, K[25], r6)
			r8 = (0.0 + r9)
			r9 = (0.0 + r5)
			r5 = (0.0 + r7)
			r7 = (r8 * r8)
			r6 = fma(r9, r9, r7)
			r7 = fma(r5, r5, r6)
			r6 = sqrt(r7)
			r10 = (r5 + K[19])
			r11 = (r8 + K[30])
			r12 = (r6 > 0.0)
			r6 = (r9 + K[29])
			r13 = K[18]
			r14 = K[29]
			r15 = K[33]
			r16 = K[31]
			r17 = r11
			r18 = r6
			r19 = r10
			if r12 then
				r12 = (0.0 < D[2][4])
				r20 = K[33]
				r21 = K[31]
				r22 = K[20]
				if r12 then
					r13 = D[2][4]
				end
				r23 = r13
				if r12 then
					r24 = (1.0 / r13)
					r23 = r24
				end
				if r12 then
					r24 = (r23 * K[33])
					r14 = r24
				end
				r24 = r14
				if r12 then
					r14 = (r23 * K[31])
					r15 = r14
				end
				r14 = r15
				if r12 then
					r15 = (r23 * K[20])
					r16 = r15
				end
				r15 = r16
				if (not r12) then
					r12 = (K[5] + 1.0)
					r16 = ((-1/0) * r12)
					r23 = exp2(r16)
					r16 = fma((-0), r23, 0)
					r23 = (0.0 - r16)
					r16 = (r12 + r23)
					r23 = (r16 * 1)
					r16 = (r23 * 0)
					r23 = (r16 * 0)
					r13 = (r16 * 0)
					r25 = (r16 * 0)
					r16 = ((-1/0) * r12)
					r12 = exp2(r16)
					r16 = fma(r12, (-1), 1)
					r12 = fma(r16, K[23], r23)
					r23 = fma(r16, K[14], r13)
					r13 = fma(r16, K[37], r25)
					r16 = (0.0 - K[34])
					r25 = (r12 + r16)
					r16 = (0.0 - K[22])
					r12 = (r23 + r16)
					r16 = (0.0 - K[16])
					r23 = (r13 + r16)
					r13 = (r25 * K[21])
					r16 = (r25 * K[32])
					r26 = (r25 * K[8])
					r25 = fma(r12, K[12], r13)
					r13 = fma(r12, K[17], r16)
					r16 = fma(r12, K[26], r26)
					r26 = fma(r23, K[36], r25)
					r25 = fma(r23, K[13], r13)
					r13 = fma(r23, K[9], r16)
					r16 = (0.0 + r26)
					r26 = (0.0 + r25)
					r25 = (0.0 + r13)
					r20 = r26
					r21 = r25
					r22 = r16
					r14 = r25
					r15 = r16
					r24 = r26
				end
				r26 = (r20 * r20)
				r16 = rsq(r7)
				r7 = fma(r21, r21, r26)
				r26 = fma(r22, r22, r7)
				r7 = (r8 * r16)
				r8 = sqrt(r26)
				r25 = (r9 * r16)
				r9 = (r5 * r16)
				r16 = (r8 > 0.0)
				if r16 then
					r16 = (r14 * 1.5)
					r14 = rsq(r26)
					r26 = (r15 * 1.5)
					r15 = (r14 * r20)
					r20 = (r14 * r21)
					r21 = (r7 * r15)
					r15 = (r14 * r22)
					r22 = fma(r25, r20, r21)
					r21 = (r24 * 1.5)
					r24 = fma(r9, r15, r22)
					r9 = fma(r24, r21, r11)
					r11 = fma(r24, r16, r6)
					r16 = fma(r24, r26, r10)
					r17 = r9
					r18 = r11
					r19 = r16
				end
			end
			r16 = (r17 * W[11][1])
			r11 = (r17 * W[10][1])
			r9 = (r17 * W[9][1])
			r10 = (r17 * W[8][1])
			r17 = fma(r18, W[11][2], r16)
			r16 = fma(r18, W[10][2], r11)
			r11 = fma(r18, W[9][2], r9)
			r9 = fma(r18, W[8][2], r10)
			r10 = fma(r19, W[11][3], r17)
			r17 = fma(r19, W[10][3], r16)
			r16 = fma(r19, W[9][3], r11)
			r11 = fma(r19, W[8][3], r9)
			r19 = (r10 + W[11][4])
			r10 = (r17 + W[10][4])
			r17 = (r16 + W[9][4])
			r16 = (r11 + W[8][4])
			r4 = r16
			r2 = r17
			r1 = r10
			r3 = r19
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

